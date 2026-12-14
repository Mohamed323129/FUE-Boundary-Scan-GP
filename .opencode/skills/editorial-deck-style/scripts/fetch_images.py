#!/usr/bin/env python3
"""
fetch_images.py - get figures for a deck, normalise them, and record where each came from.

Every image used in a slide must have a manifest entry (file, size, description, source, license).
The deck builder reads the manifest (style_kit.loadManifest) so captions and alt text are never invented.

Commands (all append to <outdir>/images.json):
  url      <url> <outdir> --key KEY --desc "what it shows" [--source "Credit"] [--license L]
  commons  "<search words>" <outdir> --key KEY [--desc "..."]      # Wikimedia Commons search, takes the best bitmap hit
  pptx     <file.pptx> <outdir>                                    # extract embedded pictures from a deck
  pdf      <file.pdf>  <outdir> [--pages 3-5]                      # extract embedded pictures from a PDF
  show     <outdir>                                                # print the manifest

Needs: python3, Pillow. 'pdf' needs poppler's pdfimages. Network commands need outbound HTTPS;
if they fail, say so to the user (they can allow the domain in network settings) and use a dashed placeholder.
"""
import argparse, json, os, re, shutil, subprocess, sys, tempfile, urllib.parse, urllib.request, zipfile

UA = {"User-Agent": "editorial-deck-style/1.0 (presentation builder; contact: owner)"}
MAXW = 1800


def _manifest_path(outdir):
    os.makedirs(outdir, exist_ok=True)
    return os.path.join(outdir, "images.json")


def _load(outdir):
    p = _manifest_path(outdir)
    return json.load(open(p)) if os.path.exists(p) else {}


def _save(outdir, m):
    json.dump(m, open(_manifest_path(outdir), "w"), indent=2, ensure_ascii=False)


def _normalise(src, dst_base):
    """Convert to PNG (diagrams/alpha) or JPEG (photos), cap width, return (path, w, h)."""
    from PIL import Image
    os.makedirs(os.path.dirname(os.path.abspath(dst_base)), exist_ok=True)
    im = Image.open(src)
    im.load()
    if im.width > MAXW:
        im = im.resize((MAXW, round(im.height * MAXW / im.width)))
    has_alpha = im.mode in ("RGBA", "LA", "P")
    if has_alpha:
        out = dst_base + ".png"
        im.convert("RGBA").save(out, optimize=True)
    else:
        out = dst_base + ".jpg"
        im.convert("RGB").save(out, quality=88)
    return out, im.width, im.height


def _record(outdir, key, path, w, h, desc="", source="", url="", license=""):
    m = _load(outdir)
    m[key] = {"file": os.path.abspath(path), "w": w, "h": h, "desc": desc, "source": source, "url": url, "license": license}
    _save(outdir, m)
    print(f"ok  {key}: {path} ({w}x{h})  source={source or '-'}")


def _get(url, dest):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=30) as r, open(dest, "wb") as f:
        shutil.copyfileobj(r, f)


def cmd_url(a):
    tmp = tempfile.mktemp()
    try:
        _get(a.url, tmp)
    except Exception as e:
        sys.exit(f"FAILED to download {a.url}: {e}\n-> tell the user; use an [ INSERT IMAGE ] placeholder for this figure.")
    host = urllib.parse.urlparse(a.url).netloc
    path, w, h = _normalise(tmp, os.path.join(a.outdir, a.key))
    _record(a.outdir, a.key, path, w, h, a.desc, a.source or host, a.url, a.license or "check source page")


def cmd_commons(a):
    q = urllib.parse.urlencode({"action": "query", "format": "json", "generator": "search", "gsrnamespace": 6,
                                "gsrsearch": a.query + " filetype:bitmap", "gsrlimit": 5, "prop": "imageinfo",
                                "iiprop": "url|extmetadata|size|mime", "iiurlwidth": MAXW})
    tmp = tempfile.mktemp()
    try:
        _get("https://commons.wikimedia.org/w/api.php?" + q, tmp)
        pages = list(json.load(open(tmp)).get("query", {}).get("pages", {}).values())
    except Exception as e:
        sys.exit(f"FAILED Commons search: {e}\n-> tell the user; use a placeholder.")
    pages.sort(key=lambda p: p.get("index", 99))
    for p in pages:
        ii = (p.get("imageinfo") or [{}])[0]
        if not ii.get("thumburl") or ii.get("mime") not in ("image/jpeg", "image/png"):
            continue
        meta = ii.get("extmetadata", {})
        lic = meta.get("LicenseShortName", {}).get("value", "")
        artist = re.sub("<[^>]+>", "", meta.get("Artist", {}).get("value", ""))
        _get(ii["thumburl"], tmp)
        path, w, h = _normalise(tmp, os.path.join(a.outdir, a.key))
        _record(a.outdir, a.key, path, w, h, a.desc or p["title"].replace("File:", ""),
                f"Wikimedia Commons{', ' + artist if artist else ''}", ii.get("descriptionurl", ""), lic)
        return
    sys.exit("No usable Commons result. Try other words or use a user-provided image.")


def cmd_pptx(a):
    os.makedirs(a.outdir, exist_ok=True)
    with zipfile.ZipFile(a.file) as z:
        names = [n for n in z.namelist() if n.startswith("ppt/media/") and re.search(r"\.(png|jpe?g|gif|webp)$", n, re.I)]
        for n in sorted(names):
            tmp = tempfile.mktemp()
            open(tmp, "wb").write(z.read(n))
            try:
                key = "pptx_" + re.sub(r"\W+", "_", os.path.splitext(os.path.basename(n))[0])
                path, w, h = _normalise(tmp, os.path.join(a.outdir, key))
            except Exception:
                continue
            if w < 120 or h < 120:
                os.remove(path); continue  # skip icons/bullets
            _record(a.outdir, key, path, w, h, "", f"extracted from {os.path.basename(a.file)}", "", "user-provided")


def cmd_pdf(a):
    os.makedirs(a.outdir, exist_ok=True)
    cmd = ["pdfimages", "-png"]
    if a.pages:
        f, _, l = a.pages.partition("-")
        cmd += ["-f", f, "-l", l or f]
    tmpd = tempfile.mkdtemp()
    subprocess.run(cmd + [a.file, os.path.join(tmpd, "i")], check=True)
    for fn in sorted(os.listdir(tmpd)):
        try:
            key = "pdf_" + os.path.splitext(fn)[0].replace("-", "_")
            path, w, h = _normalise(os.path.join(tmpd, fn), os.path.join(a.outdir, key))
        except Exception:
            continue
        if w < 200 or h < 120:
            os.remove(path); continue
        _record(a.outdir, key, path, w, h, "", f"extracted from {os.path.basename(a.file)}", "", "user-provided")


def cmd_show(a):
    print(json.dumps(_load(a.outdir), indent=2, ensure_ascii=False))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sp = ap.add_subparsers(dest="c", required=True)
    u = sp.add_parser("url"); u.add_argument("url"); u.add_argument("outdir"); u.add_argument("--key", required=True)
    u.add_argument("--desc", default=""); u.add_argument("--source", default=""); u.add_argument("--license", default=""); u.set_defaults(f=cmd_url)
    c = sp.add_parser("commons"); c.add_argument("query"); c.add_argument("outdir"); c.add_argument("--key", required=True); c.add_argument("--desc", default=""); c.set_defaults(f=cmd_commons)
    p = sp.add_parser("pptx"); p.add_argument("file"); p.add_argument("outdir"); p.set_defaults(f=cmd_pptx)
    d = sp.add_parser("pdf"); d.add_argument("file"); d.add_argument("outdir"); d.add_argument("--pages", default=""); d.set_defaults(f=cmd_pdf)
    s = sp.add_parser("show"); s.add_argument("outdir"); s.set_defaults(f=cmd_show)
    a = ap.parse_args(); a.f(a)


if __name__ == "__main__":
    main()

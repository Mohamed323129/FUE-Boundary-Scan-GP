#!/usr/bin/env python3
"""Markdown (Arabic and/or English) -> casual handwritten-style notebook PDF.

Usage: python3 md2notebook.py notes.md out.pdf --title "Course Notes" [--subtitle "Sheet 4"]

Markdown supported: # ## ### headings, paragraphs, - and 1. lists, pipe tables,
~~strike~~, ```latex blocks, raw <svg class="fig">, and ```fig blocks with JSON:
{"points": [[x,y],...], "xlim": [lo,hi], "xticks": [..], "yticks": [..],
 "marks": [[x,"label"],...], "dashed": [[[x1,y1],[x2,y2]],...]}
(y runs 0..1: a membership / aggregated-output sketch.)

Needs: pip packages markdown, beautifulsoup4, playwright; npm for fonts and KaTeX.
"""
import argparse, glob, html, json, os, pathlib, re, shutil, subprocess, sys, tarfile

import markdown
from bs4 import BeautifulSoup, NavigableString
from playwright.sync_api import sync_playwright

CACHE = pathlib.Path.home() / '.cache' / 'casual-notebook'
PKGS = {'caveat': '@fontsource/caveat', 'kalam': '@fontsource/kalam',
        'playpen': '@fontsource/playpen-sans-arabic', 'patrick': '@fontsource/patrick-hand',
        'katex': 'katex'}
INK, BLUE, RED = '#1f2340', '#1f4e8c', '#7b1f22'


def fetch():
    for key, name in PKGS.items():
        dest = CACHE / key
        if (dest / 'package').exists():
            continue
        dest.mkdir(parents=True, exist_ok=True)
        out = subprocess.run(['npm', 'pack', name, '--silent'], cwd=dest, check=True,
                             capture_output=True, text=True).stdout.strip().splitlines()[-1]
        with tarfile.open(dest / out) as t:
            t.extractall(dest)


def font(key, name):
    return (CACHE / key / 'package' / 'files' / name).as_uri()


def sketch(d):
    pts = d['points']
    lo, hi = d.get('xlim', [pts[0][0], pts[-1][0]])
    X = lambda x: 70 + 600 * (x - lo) / (hi - lo)
    Y = lambda y: 190 - 150 * y
    s = "<svg viewBox='0 0 720 225' class='fig'>"
    s += f"<path d='M70 25V190H680' fill='none' stroke='{INK}' stroke-width='1.6'/>"
    poly = ' '.join(f'{X(x):.1f},{Y(y):.1f}' for x, y in [[pts[0][0], 0]] + pts + [[pts[-1][0], 0]])
    s += f"<polygon points='{poly}' fill='{BLUE}' fill-opacity='.14' stroke='{BLUE}' stroke-width='2.6'/>"
    for a, b in d.get('dashed', []):
        s += (f"<path d='M{X(a[0])} {Y(a[1])}L{X(b[0])} {Y(b[1])}' stroke='{BLUE}' "
              "stroke-width='1.2' stroke-dasharray='3 4' fill='none'/>")
    marks = sorted(d.get('marks', []))
    for i, (v, label) in enumerate(marks):
        # alternate side and height so close marks do not collide
        anchor, dx = ('end', -5) if i % 2 == 0 and len(marks) > 1 else ('start', 5)
        y = 18 if i % 3 != 2 else 34
        s += f"<path d='M{X(v):.1f} {y + 5}V190' stroke='{RED}' stroke-width='1.8' stroke-dasharray='6 4'/>"
        s += f"<text x='{X(v) + dx:.1f}' y='{y}' text-anchor='{anchor}' fill='{RED}'>{html.escape(label)}</text>"
    for v in d.get('xticks', []):
        s += f"<text x='{X(v):.1f}' y='210' text-anchor='middle' fill='{INK}'>{v}</text>"
    for v in d.get('yticks', []):
        s += f"<text x='60' y='{Y(v) + 5}' text-anchor='end' fill='{INK}'>{v}</text>"
    return s + '</svg>'


AR = re.compile(r'[؀-ۿ]')
LA = re.compile(r'[A-Za-z]')
RUN = re.compile(r'[−+\-]?[A-Za-z0-9ėμσΣ](?:[A-Za-z0-9ėμσΣ_ .,=+−\-×*/<>↑↓←→\']*[A-Za-z0-9ėμσΣ%])?')


def direction(s):
    a, l = len(AR.findall(s)), len(LA.findall(s))
    if not a:
        return 'ltr'
    first = re.search(r'[A-Za-z؀-ۿ]', s).group()
    return 'rtl' if (AR.match(first) and a > 0.35 * l) or a > l else 'ltr'


def bidi(soup):
    for el in soup.find_all(['p', 'li', 'td', 'th', 'h2', 'h3', 'h4', 'ul', 'ol']):
        el['dir'] = direction(el.get_text())
    for lst in soup.find_all(['ul', 'ol']):
        if lst['dir'] == 'rtl':
            for li in lst.find_all('li', recursive=False):
                li['dir'] = 'rtl'
    for table in soup.find_all('table'):
        table['dir'] = 'ltr'
    # keep English and numeric runs together inside Arabic text
    for node in list(soup.find_all(string=True)):
        parent = node.find_parent(attrs={'dir': True})
        if not parent or parent['dir'] != 'rtl' or node.find_parent('svg'):
            continue
        text, last, parts = str(node), 0, []
        for m in RUN.finditer(text):
            parts.append(NavigableString(text[last:m.start()]))
            b = soup.new_tag('bdi', dir='ltr')
            b.string = m.group()
            parts.append(b)
            last = m.end()
        if parts:
            parts.append(NavigableString(text[last:]))
            node.replace_with(*parts)


def convert(src):
    stash = []

    def keep(h):
        stash.append(h)
        return f'\n\n<div data-k="{len(stash) - 1}"></div>\n\n'

    def math(m):
        s = m.group(1).strip()
        parts = re.split(r',\s*\\quad', s)
        if len(parts) > 1:
            s = r'\begin{gathered}' + r' \\[4pt] '.join(parts) + r'\end{gathered}'
        return keep(f'<div class="math">{html.escape(s)}</div>')

    src = re.sub(r'^```latex\s*\n(.*?)^```\s*$', math, src, flags=re.M | re.S)
    src = re.sub(r'^```fig\s*\n(.*?)^```\s*$', lambda m: keep(sketch(json.loads(m.group(1)))),
                 src, flags=re.M | re.S)
    src = re.sub(r'~~(.+?)~~', r'<s>\1</s>', src)
    body = markdown.markdown(src, extensions=['tables', 'fenced_code', 'sane_lists'])
    soup = BeautifulSoup(body, 'html.parser')
    bidi(soup)
    out = str(soup)
    for i, h in enumerate(stash):
        out = out.replace(f'<div data-k="{i}"></div>', h)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('src'); ap.add_argument('out')
    ap.add_argument('--title', required=True); ap.add_argument('--subtitle', default='')
    a = ap.parse_args()
    fetch()
    body = convert(pathlib.Path(a.src).read_text(encoding='utf-8'))
    kat = CACHE / 'katex' / 'package' / 'dist'
    latin = 'U+0000-00FF,U+2013-2044,U+2212'
    arabic = 'U+0600-06FF,U+0750-077F,U+FB50-FDFF,U+FE70-FEFF'
    css = f"""
@font-face{{font-family:Num;src:url({font('patrick','patrick-hand-latin-400-normal.woff2')});unicode-range:U+0030-0039}}
@font-face{{font-family:Cav;font-weight:700;src:url({font('caveat','caveat-latin-700-normal.woff2')})}}
@font-face{{font-family:Kal;src:url({font('kalam','kalam-latin-400-normal.woff2')});unicode-range:{latin}}}
@font-face{{font-family:Kal;src:url({font('kalam','kalam-latin-ext-400-normal.woff2')});unicode-range:U+0100-024F}}
@font-face{{font-family:Kal;font-weight:700;src:url({font('kalam','kalam-latin-700-normal.woff2')});unicode-range:{latin}}}
@font-face{{font-family:Play;src:url({font('playpen','playpen-sans-arabic-arabic-400-normal.woff2')});unicode-range:{arabic}}}
@font-face{{font-family:Play;font-weight:700;src:url({font('playpen','playpen-sans-arabic-arabic-700-normal.woff2')});unicode-range:{arabic}}}
@page{{size:A4;margin:12mm}}
body{{margin:0;padding:2mm 6mm;background:#fffdf3;color:{INK};font:13pt/1.75 Num,Kal,Play,'DejaVu Sans',sans-serif;
 box-decoration-break:clone;-webkit-box-decoration-break:clone;-webkit-print-color-adjust:exact;print-color-adjust:exact}}
h1,h2,h3,h4{{font-family:Cav,Play,cursive;color:{RED};font-weight:700;line-height:1.25;break-after:avoid}}
h1{{font-size:38pt;text-align:center;margin:4mm 0 2mm;border-bottom:2.5px solid {RED};padding-bottom:3mm}}
.sub{{text-align:center;font-family:Cav,Play;font-size:20pt;color:{RED};margin:0 0 4mm}}
h2{{font-size:26pt;margin:8mm 0 3mm;border-bottom:1.8px dashed #a8716f;padding-bottom:1mm}}
h3,h4{{font-size:18pt;margin:5mm 0 2mm}}
p{{margin:0 0 3mm;orphans:3;widows:3}}
ul,ol{{margin:0 0 3mm;padding-inline-start:7mm}}
li{{margin-bottom:2mm;break-inside:avoid}}
.keep,table,.fig,.math{{break-inside:avoid}}
table{{border-collapse:collapse;margin:2mm auto 4mm;font-size:11.5pt;line-height:1.55}}
th,td{{border:1.4px solid #a8716f;padding:.6mm 3.2mm;text-align:center}}
th{{font-weight:700;color:{RED};background:#faf3e3}}
s{{color:#999;text-decoration-color:{RED};text-decoration-thickness:2px}}
.math{{color:{BLUE};margin:1mm 0 3mm;text-align:center;direction:ltr}}
.katex-display{{margin:.4em 0}}
.fig{{display:block;width:100%;margin:1mm 0 3mm;font-family:Num,Kal;font-size:15px}}
bdi{{unicode-bidi:isolate}}
"""
    sub = f'<div class="sub">{html.escape(a.subtitle)}</div>' if a.subtitle else ''
    page = f"""<!DOCTYPE html><html><head><meta charset="utf-8">
<link rel="stylesheet" href="{(kat / 'katex.min.css').as_uri()}"><style>{css}</style>
<script src="{(kat / 'katex.min.js').as_uri()}"></script></head><body>
<h1>{html.escape(a.title)}</h1>{sub}{body}</body></html>"""
    htmlfile = pathlib.Path(a.out).resolve().with_suffix('.html')
    htmlfile.write_text(page, encoding='utf-8')

    with sync_playwright() as p:
        opts = {'args': ['--allow-file-access-from-files']}
        chrome = shutil.which('google-chrome') or shutil.which('chromium')
        if chrome:
            opts['executable_path'] = chrome
        br = p.chromium.launch(**opts)
        pg = br.new_page(viewport={'width': 703, 'height': 1000})
        pg.goto(htmlfile.as_uri())
        pg.emulate_media(media='print')
        bad = pg.evaluate("""async()=>{
          const bad=[];
          for(const d of document.querySelectorAll('.math')){
            const tex=d.textContent;
            try{katex.render(tex,d,{displayMode:true,throwOnError:true})}catch(e){bad.push(tex)}
          }
          await document.fonts.ready;
          // glue headings and "label:" lines to the block that follows
          for(const el of [...document.querySelectorAll('body > h2, body > h3, body > h4, body > p')].reverse()){
            const label=el.tagName!=='P'||el.textContent.trim().endsWith(':');
            const next=el.nextElementSibling;
            if(!label||!next) continue;
            const w=document.createElement('div'); w.className='keep';
            el.before(w); w.append(el,next);
          }
          // shrink anything wider than the text column
          const max=document.body.clientWidth-46;
          for(const el of document.querySelectorAll('.math, table')){
            let w=el.getBoundingClientRect().width;
            if(el.classList.contains('math')){
              const r=[...el.querySelectorAll('.base')].map(b=>b.getBoundingClientRect());
              w=r.length?Math.max(...r.map(x=>x.right))-Math.min(...r.map(x=>x.left)):0;
            }
            if(w>max) el.style.zoom=(max/w).toFixed(3);
          }
          return bad;}""")
        pg.pdf(path=a.out, print_background=True, prefer_css_page_size=True)
        br.close()
    htmlfile.unlink()
    if bad:
        sys.exit('KaTeX failed on: ' + ' | '.join(bad))
    print('wrote', a.out)


if __name__ == '__main__':
    main()

# Escalation message to the Env Keeper (template)

Send this when a capability is missing. Keep it short and factual; one message, no follow-up spam.

```
TO: Env Keeper
FROM: <agent name>
SUBJECT: Request to acquire a tool/skill: <capability>

TASK I WAS GIVEN
<one line: e.g. "Build a 12-slide thesis deck in the house style with figures from two PDFs">

WHAT IS MISSING
<one line: e.g. "I cannot embed fetched images with alt text; python-pptx/pptxgenjs is not installed and I have no shell">
What I already did without it: <outline, copy, notes, placeholders>

PROPOSED REPOS (best first)
1. <owner/repo> - <URL>
   License: <MIT/...>   Last commit: <date>   Stars: <n>
   Why it fits: <1 line>
   Checked: README + code skimmed; no credential use, no remote code execution, no data upload  (say what you checked)
   Install: <exact commands, e.g. npm install pptxgenjs / git clone ... / pip install ...>
2. ...

WHAT I NEED FROM YOU
Please review, download/install it (or add it to my skills), and tell me when it is available.
I will not install or run it myself without your approval.
```

Rules: only propose public repos with an OSI license; quote the license exactly; never include tokens or private data in the message; if nothing suitable exists, say so and propose the closest alternative (for example a manual step for the user).

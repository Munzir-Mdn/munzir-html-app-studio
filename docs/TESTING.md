# Test plan
Status: NOT RUN on Flutter or devices. CI workflow supplied.

| ID | Procedure | Expected |
|---|---|---|
| T01 | Import sample HTML, calculate | 50 V |
| T02 | Import ZIP with root index and relative CSS/JS | renders and executes |
| T03 | ZIP without index | rejected |
| T04 | traversal, absolute paths, symlink, duplicates | rejected; no outside writes |
| T05 | oversized archive and >500 entries | rejected without crash; memory bounded (release blocker) |
| T06 | restart | projects and theme retained |
| T07 | delete cancel then confirm | only confirmed project removed |
| T08 | full-screen and exit | controls usable |
| T09 | airplane mode | local sample works |
| T10 | HTTP, HTTPS, fetch, iframe, WebSocket, redirect | no outbound traffic, verify via proxy |
| T11 | attempt other project and private file access | denied |
| T12 | camera/microphone request | denied |
| T13 | iOS and Android real devices, dark/light, large text | usable, no crash |

Run flutter analyze and flutter test first. Record OS/device, Flutter version, result, evidence and defects for each test. T05/T10/T11 are release blockers. Unit tests supplied cover path validation and HTML import/delete only.

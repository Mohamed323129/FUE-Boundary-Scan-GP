# Findings (verifier and reviewer write here)
# format: [open|closed] file:line | symptom | likely cause | found by
[closed] ise_smoke/isim.log:1 | Failed to communicate with child process; Application Error 0x40000015 in libSimBridgeData.dll | Replaced project-local libPortability.dll with verified hotfix after backup; clean retry produced waveform and SMOKE PASS at 120 ns | env-keeper

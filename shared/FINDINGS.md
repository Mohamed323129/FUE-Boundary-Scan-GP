# Findings (verifier and reviewer write here)
# format: [open|closed] file:line | symptom | likely cause | found by
[closed] ise_smoke/isim.log:1 | Failed to communicate with child process; Application Error 0x40000015 in libSimBridgeData.dll | Replaced project-local libPortability.dll with verified hotfix after backup; clean retry produced waveform and SMOKE PASS at 120 ns | env-keeper
[open] BS_Datapath/Bypass_Register.vhd:17 | ISE copy tests CaptureDR before ShiftDR; src/Bypass_Register.vhd tests ShiftDR first (tb expects shift priority) | Two independent builds: ISE GUI version from owner's module code, src/ version from tutor-coder | opencode-session
[open] BS_Datapath/BSR_in.vhd,BSR_out.vhd,TDO_Mux.vhd | ISE copies expose no SO_bus, use WIDTH generics (9/6) and port TDO_mux_out; src/ and tb/ expect SO_bus, fixed 8:0/5:0 and port TDO | Same two-build divergence; ISE hierarchy is internally consistent, cross-check against src/tb is not | opencode-session
[open] BS_Datapath/BSR_out.v | VHDL text saved with .v (Verilog) extension, duplicate of BSR_out.vhd, not referenced in .xise | New Source wizard created a Verilog source, content then replaced by hand | opencode-session

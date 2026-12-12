---
name: ise-win11-fixes
description: Known symptoms and verified fixes for running Xilinx ISE 14.7 (ISim, XST, installer) natively on Windows 11, plus WSL path and line-ending issues. Use when ISE, ISim or GHDL misbehaves.
compatibility: opencode
---
## Rules
- ISE runs natively on Windows 11 from E:\Xilinx. No virtual machine. Agents never modify C:\Xilinx, E:\Xilinx or Windows settings: they give commands for the owner to run.
- Say where each command runs: Windows PowerShell (Administrator), Windows cmd (Administrator), or Ubuntu.
- One diagnostic step at a time. Ask for the real error text before proposing anything.

## Known fixes (community guides plus this machine's verified installation)
| Symptom | Cause | Fix |
|---|---|---|
| Installer complains about Visual C++ 2008 runtime although installed | env var missing | System variable XILINX_VC_CHECK_NOOP=1, reopen terminals, rerun installer |
| 32-bit xsetup says boost_filesystem-vc90-mt-p-1_38.dll is missing | DLL absent from bin\nt but present in bin\nt64 | Use bin\nt64\xsetup.exe; do not copy DLLs between architectures (verified on this machine) |
| Installer hangs near 91% (Enabling WebTalk) | SmartHeap in libPortability.dll | Back up and replace libPortability.dll (nt and nt64) with the supplied hotfix; in elevated cmd run `E:\Xilinx\14.7\ISE_DS\ISE\bin\nt64\xwebtalk.exe -install on` |
| xwebtalk.exe crash, exception 0xc0000374 | same heap problem | same DLL hotfix |
| ISE stops at splash screen | old libPortability.dll still in place | apply the hotfix to nt64 (and nt) copies, run ISE as Administrator once |
| Synthesize never finishes | libPortability.dll in ISE\lib\nt64 and common\lib\nt64 | replace both copies with the hotfix versions |
| ISim will not open or hangs | same DLL, possibly copies elsewhere | search for other libPortability.dll copies and compare hashes with the hotfix one (candidate fix, unverified) |
| PlanAhead shows splash but never opens | 64-bit PlanAhead compatibility | supplied rdiArgs.bat forces win32; back up the original first (candidate fix, not applied yet) |
| JTAG cable not found | old cable drivers blocked on Windows 11 | defer unless a board is actually connected |

Hotfix used on this machine: G:\xilinx-ise-win10-hang-hotfix.zip. Original DLLs were preserved as libPortability.dll.original.bak.

## Read-only diagnostics (ask permission before running)
- Env var: `powershell.exe -NoProfile -Command "[Environment]::GetEnvironmentVariable('XILINX_VC_CHECK_NOOP','Machine')"`
- DLL hash: `powershell.exe -NoProfile -Command "Get-FileHash 'E:\Xilinx\14.7\ISE_DS\ISE\lib\nt64\libPortability.dll'"`
- Installer log: `E:\Xilinx\14.7\ISE_DS\.xinstall\install_debug.log`

## WSL and project-folder issues
- Keep the project at E:\GP (/mnt/e/GP), no spaces in the path. Do not open it through \\wsl$ in ISE.
- CRLF/LF: `.gitattributes` forces LF in the repo. If GHDL complains about odd characters, run `dos2unix <file>`.
- Files not seen on the other side: check the path and that the file was saved; run `ls -la /mnt/e/GP/src`.
- Never put the VHDL sources only inside the Linux home folder; ISE cannot see them reliably.

## GHDL vs ISE differences
- ISE (XST) is stricter on synthesizability; GHDL is stricter on some type rules. A design must pass both.
- Signal initial values (:=) are ignored by some targets; simulation can pass while hardware does not.

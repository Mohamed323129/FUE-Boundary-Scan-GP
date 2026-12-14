<#
Run an OpenCode task and resume it automatically when NVIDIA answers
"Service temporarily overloaded" / HTTP 429 / "queue max_wait_ms limit reached".

Example:
  .\scripts\opencode-retry.ps1 -Agent orchestrator -Prompt "Plan the next block"

On overload it waits, then resumes the last session with "continue".
#>
param(
  [Parameter(Mandatory)][string]$Prompt,
  [string]$Agent = 'env-keeper',
  [int]$MaxAttempts = 8,
  [int]$WaitSeconds = 30,
  [string]$Opencode = '/home/m7md/.opencode/bin/opencode'
)

$overload = 'HTTP 429|overloaded|max_wait_ms'
$opencode = $Opencode
$message = $Prompt

for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
  $wslArgs = @('-d', 'Ubuntu', '--cd', '/mnt/e/GP', '--', $opencode, 'run', '--agent', $Agent, '--auto')
  if ($resume) { $wslArgs += '--continue' }
  $wslArgs += $message

  Write-Host "=== attempt $attempt ==="
  & wsl.exe @wslArgs 2>&1 | Tee-Object -Variable output | ForEach-Object { "$_" }
  $code = $LASTEXITCODE
  $text = $output -join "`n"

  if ($code -eq 0 -and $text -notmatch $overload) { exit 0 }
  if ($text -notmatch $overload) { exit $code }

  if ($attempt -lt $MaxAttempts) {
    Write-Host "=== overloaded, resuming in $WaitSeconds s ==="
    Start-Sleep -Seconds $WaitSeconds
    $resume = $true
    $message = 'continue'
  }
}
exit 1

# keys.ps1 -Title <substring> -Keys <SendKeys string>: sends keys to a window.
param([string]$Title, [string]$Keys)
. "$PSScriptRoot\win.ps1"
Add-Type -AssemblyName System.Windows.Forms
$w = Find-Window $Title
[UiWin]::SetForegroundWindow($w.Handle) | Out-Null; Start-Sleep -Milliseconds 200
[System.Windows.Forms.SendKeys]::SendWait($Keys)

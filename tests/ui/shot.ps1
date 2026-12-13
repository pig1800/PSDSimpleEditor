# shot.ps1 -Title <substring> -Out <png>: screenshot of a window (brought to front first).
param([string]$Title, [string]$Out)
. "$PSScriptRoot\win.ps1"
Add-Type -AssemblyName System.Drawing
$w = Find-Window $Title
[UiWin]::SetForegroundWindow($w.Handle) | Out-Null; Start-Sleep -Milliseconds 300
$r = $w.Rect
$bmp = New-Object System.Drawing.Bitmap ($r.R - $r.L), ($r.B - $r.T)
[System.Drawing.Graphics]::FromImage($bmp).CopyFromScreen($r.L, $r.T, 0, 0, $bmp.Size)
$bmp.Save($Out)
Write-Output "saved $($bmp.Width)x$($bmp.Height)"

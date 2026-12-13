# dragfiles.ps1 -X1 -Y1 -Title <t> [-Shift]: press at screen (X1,Y1) (a drag source, see dragsource.ps1),
# move onto the canvas of window -Title, release. -Shift holds Shift while dragging and dropping.
param([int]$X1, [int]$Y1, [string]$Title, [switch]$Shift)
. "$PSScriptRoot\win.ps1"
$r = (Find-Window $Title).Rect
$X2 = $r.L + 200; $Y2 = $r.T + 400
[UiWin]::SetCursorPos($X1, $Y1) | Out-Null; Start-Sleep -Milliseconds 150
[UiWin]::mouse_event(2, 0, 0, 0, [IntPtr]::Zero); Start-Sleep -Milliseconds 200
if ($Shift) { [UiWin]::keybd_event(0x10, 0, 0, [IntPtr]::Zero) }
for ($i = 1; $i -le 30; $i++) {
  [UiWin]::SetCursorPos($X1 + [int](($X2 - $X1) * $i / 30), $Y1 + [int](($Y2 - $Y1) * $i / 30)) | Out-Null
  [UiWin]::mouse_event(1, 0, 0, 0, [IntPtr]::Zero); Start-Sleep -Milliseconds 30
}
Start-Sleep -Milliseconds 300
[UiWin]::mouse_event(4, 0, 0, 0, [IntPtr]::Zero); Start-Sleep -Milliseconds 200
if ($Shift) { [UiWin]::keybd_event(0x10, 0, 2, [IntPtr]::Zero) }
Write-Output "dropped"

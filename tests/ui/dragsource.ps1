# dragsource.ps1 -Paths <files/folders> -ResultFile <txt>: a drag source like Explorer at screen
# (100,100): offers Copy|Move|Link for a FileDrop of -Paths and writes the effect the target chose.
param([string[]]$Paths, [string]$ResultFile)
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type 'using System.Runtime.InteropServices; public static class Dpi { [DllImport("user32.dll")] public static extern bool SetProcessDPIAware(); }'
[Dpi]::SetProcessDPIAware() | Out-Null
$form = New-Object System.Windows.Forms.Form
$form.Text = "DragSourceTest"; $form.StartPosition = "Manual"
$form.Location = New-Object System.Drawing.Point(100, 100); $form.Size = New-Object System.Drawing.Size(220, 120); $form.TopMost = $true
$form.Add_MouseDown({
  $data = New-Object System.Windows.Forms.DataObject
  $list = New-Object System.Collections.Specialized.StringCollection
  foreach ($p in $Paths) { [void]$list.Add($p) }
  $data.SetFileDropList($list)
  $all = [System.Windows.Forms.DragDropEffects]::Copy -bor [System.Windows.Forms.DragDropEffects]::Move -bor [System.Windows.Forms.DragDropEffects]::Link
  $effect = $form.DoDragDrop($data, $all)
  Set-Content -Path $ResultFile -Value $effect
  $form.Close()
})
[System.Windows.Forms.Application]::Run($form)

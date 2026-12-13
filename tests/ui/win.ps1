# Shared helpers: dot-source me. Finds a visible top-level window by title substring (physical pixels).
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class UiWin {
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc f, IntPtr p);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, int d, IntPtr e);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, IntPtr extra);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  public struct RECT { public int L, T, R, B; }
  public static IntPtr Find(string t) {
    IntPtr found = IntPtr.Zero;
    EnumWindows((h, p) => { var sb = new StringBuilder(512); GetWindowText(h, sb, 512);
      if (IsWindowVisible(h) && sb.ToString().Contains(t)) { found = h; return false; } return true; }, IntPtr.Zero);
    return found;
  }
}
"@
[UiWin]::SetProcessDPIAware() | Out-Null
function Find-Window([string]$Title) {
  $h = [UiWin]::Find($Title)
  if ($h -eq [IntPtr]::Zero) { throw "window '$Title' not found" }
  $r = New-Object UiWin+RECT; [UiWin]::GetWindowRect($h, [ref]$r) | Out-Null
  return @{ Handle = $h; Rect = $r }
}

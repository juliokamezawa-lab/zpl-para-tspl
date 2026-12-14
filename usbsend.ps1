# Envia bytes crus (TSPL) para uma impressora USB pela interface de dispositivo do Windows, sem driver de impressão.
# Uso: powershell -File usbsend.ps1 -File etiqueta.bin   |   -Text "SELFTEST`r`n"   [-Vid 0FE6]
param([string]$Text = "", [string]$File = "", [string]$Vid = "0FE6")
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices; using Microsoft.Win32.SafeHandles;
public class UsbP3 {
 [DllImport("kernel32.dll", SetLastError=true, CharSet=CharSet.Unicode)] public static extern SafeFileHandle CreateFile(string n, uint a, uint s, IntPtr sa, uint c, uint f, IntPtr t);
 [DllImport("kernel32.dll", SetLastError=true)] public static extern bool WriteFile(SafeFileHandle h, byte[] b, int n, out int w, IntPtr o);
}
"@ -ErrorAction SilentlyContinue
$dev = Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceClasses\{28d78fad-5a12-11d1-ae5b-0000f803a8c2}' |
  ForEach-Object { $_.PSChildName } | Where-Object { $_ -match "VID_$Vid" }
$ok = $false
foreach ($d in $dev) {
  $path = $d -replace '^##\?#', '\\?\'
  $h = [UsbP3]::CreateFile($path, [Convert]::ToUInt32('C0000000', 16), 3, [IntPtr]::Zero, 3, 0, [IntPtr]::Zero)
  if ($h.IsInvalid) { continue }
  if ($File) { $bytes = [IO.File]::ReadAllBytes($File) } else { $bytes = [Text.Encoding]::ASCII.GetBytes($Text) }
  $w = 0; $r = [UsbP3]::WriteFile($h, $bytes, $bytes.Length, [ref]$w, [IntPtr]::Zero); $h.Close()
  "porta=$path ok=$r bytes=$w/$($bytes.Length)"; $ok = $true; break
}
if (-not $ok) { "nenhuma porta da impressora abriu" }

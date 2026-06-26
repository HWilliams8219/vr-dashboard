$ErrorActionPreference = 'SilentlyContinue'
$log = 'H:\VR\space-cleanup.log'
function Log($m){ "$((Get-Date).ToString('HH:mm:ss'))  $m" | Tee-Object -FilePath $log -Append }

$before = (Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace
Log ("START  Free C: = {0:N2} GB" -f ($before/1GB))

# 1. Windows Update download cache (~9.6 GB)
Log "Stopping Windows Update services..."
Stop-Service wuauserv -Force
Stop-Service bits -Force
Log "Clearing SoftwareDistribution\Download..."
Remove-Item 'C:\Windows\SoftwareDistribution\Download\*' -Recurse -Force
Start-Service bits
Start-Service wuauserv
Log "Update cache cleared, services restarted."

# 2. Leftover Windows upgrade folders
foreach ($d in @('C:\$WINDOWS.~BT','C:\$WINDOWS.~WS','C:\$WinREAgent')) {
  if (Test-Path $d) { Log "Removing $d"; Remove-Item $d -Recurse -Force }
}

# 3. Windows Temp (system)
Remove-Item 'C:\Windows\Temp\*' -Recurse -Force

# 4. Old Windows Error Reporting / CrashDumps
Remove-Item 'C:\ProgramData\Microsoft\Windows\WER\*' -Recurse -Force

$mid = (Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace
Log ("After cache+leftovers  Free C: = {0:N2} GB  (reclaimed {1:N2} GB)" -f ($mid/1GB), (($mid-$before)/1GB))

# 5. DISM component cleanup (WinSxS) - the slow part
Log "Running DISM component cleanup (this can take several minutes)..."
Dism.exe /Online /Cleanup-Image /StartComponentCleanup /ResetBase | Out-Null
Log "DISM done."

$after = (Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace
Log ("DONE  Free C: = {0:N2} GB  (total reclaimed {1:N2} GB)" -f ($after/1GB), (($after-$before)/1GB))
"FINISHED" | Out-File 'H:\VR\space-cleanup.done' -Encoding ascii

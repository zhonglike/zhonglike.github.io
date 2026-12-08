# fix SSH key auth on tongyong (run as Administrator)
$ErrorActionPreference='Continue'
$f='C:\ProgramData\ssh\administrators_authorized_keys'
New-Item -ItemType Directory -Path 'C:\ProgramData\ssh' -Force | Out-Null
Set-Content $f 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOwM3CiOrbwodFSaBlJqczvcDKIwDLKP6rIpH0UCf+jw hatch'
icacls $f /inheritance:r /grant 'SYSTEM:F' /grant 'Administrators:F' /setowner 'Administrators'
Set-Service sshd -StartupType Automatic
Restart-Service sshd
Get-Service sshd | Format-List Name,Status,StartType
icacls $f
Write-Host 'FIX DONE - tell Muse to retry SSH'

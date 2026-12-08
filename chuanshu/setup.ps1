# tongyong setup: Tailscale + OpenSSH + share (run as Administrator)
$ErrorActionPreference='Continue'
Write-Host '== Step 1: install Tailscale =='
Invoke-WebRequest 'https://pkgs.tailscale.com/stable/tailscale-setup-latest.exe' -OutFile "$env:TEMP\ts.exe" -UseBasicParsing
Start-Process "$env:TEMP\ts.exe" -ArgumentList '/quiet','/norestart' -Wait
Write-Host '== Step 2: tailscale up (open the printed URL, log in, approve) =='
& "$env:ProgramFiles\Tailscale\tailscale.exe" up --hostname=tongyong --accept-dns=false
Write-Host '== Step 3: OpenSSH + key + share =='
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Set-Service sshd -StartupType Automatic; Start-Service sshd
New-Item -ItemType Directory -Path 'C:\ProgramData\ssh' -Force | Out-Null
Set-Content 'C:\ProgramData\ssh\administrators_authorized_keys' 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOwM3CiOrbwodFSaBlJqczvcDKIwDLKP6rIpH0UCf+jw hatch'
icacls 'C:\ProgramData\ssh\administrators_authorized_keys' /inheritance:r /grant 'SYSTEM:F' /grant 'Administrators:F'
New-NetFirewallRule -Name 'OpenSSH-Tailscale' -DisplayName 'OpenSSH-Tailscale' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 -InterfaceAlias 'Tailscale' -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path 'C:\Share' -Force | Out-Null
New-SmbShare -Name 'Share' -Path 'C:\Share' -FullAccess 'zhonglike' -ErrorAction SilentlyContinue
Set-NetConnectionProfile -InterfaceAlias 'Tailscale' -NetworkCategory Private
Enable-NetFirewallRule -DisplayGroup 'File and Printer Sharing'
Write-Host '== DONE. Send this IP back: =='
& "$env:ProgramFiles\Tailscale\tailscale.exe" ip -4
Read-Host 'Press Enter to close'

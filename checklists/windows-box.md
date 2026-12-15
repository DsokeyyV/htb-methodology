# Windows Box Checklist

Box: `__________`  Target: `__________`  Difficulty: `__________`  Date: `__________`

## Setup
- [ ] VPN connected, `$LHOST` = tun0 IP, target reachable
- [ ] Workspace created, notes started
- [ ] Hostnames added to `/etc/hosts`

## Recon
- [ ] Full TCP scan
- [ ] Deep scan (`-sC -sV -O`) + UDP scan
- [ ] SMB: OS discovery, shares, signing, null/guest, RID brute
- [ ] WinRM / RDP / LDAP / Kerberos / MSSQL identified
- [ ] Web enumeration if HTTP ports open (same as Linux web phase)
- [ ] `searchsploit` for SMB/other service versions
- [ ] Ports table completed in notes

## Foothold
- [ ] Initial access vector identified (web, SMB, WinRM, MSSQL, leaked creds, etc.)
- [ ] Exploit verified and adapted; payload generated
- [ ] Listener running; shell stabilized (evil-winrm preferred if WinRM)
- [ ] `whoami`, `whoami /priv`, `whoami /groups`, `systeminfo` saved
- [ ] `user.txt` read and saved

## Windows Privesc
- [ ] `whoami /all` reviewed (privileges, groups, integrity level, domain)
- [ ] winPEAS / PowerUp `Invoke-AllChecks` / Seatbelt / SharpUp run
- [ ] SeImpersonate / SeAssignPrimaryToken → PrintSpoofer / GodPotato / JuicyPotato
- [ ] SeBackupPrivilege / SeRestorePrivilege → SAM/SYSTEM dump
- [ ] SeTakeOwnership / SeDebug / SeLoadDriver checked
- [ ] Unquoted service paths (`wmic`/PowerShell) + writable path dirs
- [ ] Weak service binary/config permissions (`accesschk`, `sc qc`, `icacls`)
- [ ] Scheduled tasks / autoruns / registry Run keys
- [ ] AlwaysInstallElevated checked
- [ ] Credentials: `cmdkey /list`, PowerShell history, unattend/sysprep, IIS config, PuTTY/FileZilla/VNC, configs, registry, env, descriptions
- [ ] Admin but Medium integrity → UAC bypass
- [ ] Installed software / old apps checked
- [ ] `systeminfo` + hotfixes → wesng / Watson / Sherlock
- [ ] AV/Defender status checked; tools compatible
- [ ] Domain-joined? → BloodHound collected, cached creds checked, go to AD checklist
- [ ] Local Administrator/SYSTEM shell obtained; second proof flag read

## Wrap-Up
- [ ] Attack chain diagram, timeline, root cause, remediation
- [ ] Flags/screenshots saved
- [ ] Write-up written using template

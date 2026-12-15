# Active Directory Box Checklist

Domain: `__________`  DC: `__________`  Initial target: `__________`  Date: `__________`

## Setup
- [ ] VPN connected, `$LHOST` = tun0 IP
- [ ] `/etc/hosts` has DC hostname + all discovered hosts
- [ ] Time synced: `sudo ntpdate -u $DC`

## Unauthenticated Enumeration
- [ ] Ports 53/88/135/139/389/445/464/636/3268/5985 scanned
- [ ] `nxc smb $DC` / `nxc smb $TARGET` (domain, hostname, OS, signing)
- [ ] `enum4linux-ng -A`
- [ ] Null/guest SMB shares, RPC (`rpcclient`), RID brute
- [ ] LDAP rootDSE + anonymous bind attempt
- [ ] Usernames collected (`ad/users.txt`) and validated with `kerbrute userenum`
- [ ] AS-REPRoast checked and hashes cracked if any
- [ ] GPP `cpassword` checked in SYSVOL
- [ ] Password spraying done (lockout policy checked first)
- [ ] Web app leaks / configs / SNMP gave usernames or creds

## Credentials Obtained
- [ ] Valid domain user (how? `__________`)
- [ ] Password/hash tested on SMB, LDAP, WinRM, RDP, SSH, MSSQL
- [ ] `Pwn3d!` hosts noted (local admin)
- [ ] Additional creds found on local privesc of any host

## BloodHound
- [ ] Collected with `bloodhound-python` or `SharpHound`
- [ ] Imported and shortest paths reviewed
- [ ] Kerberoastable / AS-REPRoastable users listed
- [ ] ACL edges (GenericAll/GenericWrite/WriteDACL/WriteOwner/ForceChangePassword/AddMember) identified
- [ ] Delegation (unconstrained/constrained/RBCD) checked
- [ ] ADCS findings reviewed (if CA present)
- [ ] Sessions / local admin rights on computers reviewed

## Exploitation Paths
- [ ] Kerberoasting → cracked password
- [ ] Targeted Kerberoasting (via ACL) if applicable
- [ ] ForceChangePassword / GenericAll user takeover
- [ ] Group AddMember (Domain Admins / privileged groups)
- [ ] WriteDACL → DCSync rights (`bloodyAD add dcsync`)
- [ ] RBCD (create computer + rbcd + getST)
- [ ] Shadow credentials
- [ ] ADCS: `certipy find -vulnerable` → ESC exploited → PFX → NT hash
- [ ] Unconstrained delegation → coercion + capture TGT
- [ ] Constrained delegation → `getST -impersonate`
- [ ] GPP / LAPS / gMSA passwords
- [ ] Unpatched DC bugs checked if applicable (zerologon, noPac, PrintNightmare)
- [ ] Trust relationships enumerated (multi-domain)

## Domain Dominance
- [ ] DCSync succeeded (`secretsdump -just-dc-ntlm`)
- [ ] Administrator hash usable (psexec/wmiexec/evil-winrm)
- [ ] Golden/Silver ticket created if needed
- [ ] All required flags collected from all machines
- [ ] Persistence/cleanup notes (lab only)

## Wrap-Up
- [ ] AD attack path diagram and timeline
- [ ] Root cause / remediation for each misconfiguration
- [ ] Write-up written using template

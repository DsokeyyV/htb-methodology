# Hack The Box — `<MACHINE>`

| | |
|---|---|
| **OS** | Linux / Windows |
| **Difficulty** | Easy / Medium / Hard |
| **Points** | |
| **Release / Retirement** | |
| **Tags** | `#web` `#lfi` `#privesc` ... |

## Summary

One short paragraph: the overall chain from initial access to domain/local admin.

**Attack chain:** `recon → vector 1 → vector 2 → privesc → root`

---

## 1. Reconnaissance

### Port Scan

```text
# trimmed nmap output or table
```

| Port | Service | Version | Notes |
|---|---|---|---|
| | | | |

### Web / Service Enumeration

Describe vhosts, directories, technologies, shares, users found. Include only relevant results, not raw tool dumps.

---

## 2. Foothold

### Vulnerability

Explain what the vulnerability is and why it exists on this target.

### Exploitation

Step-by-step commands / HTTP requests and key responses:

```bash
# commands
```

```http
POST /... HTTP/1.1
...
```

### Shell

How the initial shell was obtained and stabilized.

---

## 3. Privilege Escalation

### Enumeration

Relevant findings (from manual checks + linpeas/winPEAS):

```text
# trimmed output
```

### Exploitation

Explain why the misconfiguration works and how to exploit it:

```bash
# commands
```

### Proof

`whoami` / `id` output and the final flag (respect HTB rules for active vs retired machines).

---

## 4. Flags

- `user.txt`: `<flag>`
- `root.txt` / `Administrator`: `<flag>`

---

## 5. Root Cause & Remediation

| Finding | Root cause | Remediation |
|---|---|---|
| | | |
| | | |

---

## 6. Lessons Learned

- What took the longest and why:
- What to try earlier next time:
- New tools/techniques learned:

---

## 7. References

- CVE / vendor advisory:
- Tool / documentation:

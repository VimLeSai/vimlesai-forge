# DNS for forge.vimlesai.io

`vimlesai.io` nameservers are **GoDaddy** (`ns07/ns08.domaincontrol.com`), not Hostinger DNS. Hostinger API cannot create these records.

## Required records (DNS only / grey cloud — no CDN proxy)

| Type | Name | Value | TTL |
|------|------|-------|-----|
| A | `forge` | `189.72.179.155` | 300–600 |
| AAAA | `forge` | `2a02:4780:63:62d2::1` | 300–600 |

GoDaddy → Domains → vimlesai.io → DNS → Add.

Verify:

```bash
dig +short A forge.vimlesai.io @8.8.8.8
dig +short AAAA forge.vimlesai.io @8.8.8.8
```

Expect Hostinger IPs above. Traefik then issues Let's Encrypt for `forge.vimlesai.io`.

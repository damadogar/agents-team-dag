# Reverse proxy, TLS, DNS y correo

El host casi nunca expone la app directo: delante va un **reverse proxy** que
termina TLS, enruta, aplica headers y rate-limit. atlas lo opera.

## 1. Elección de proxy (por contexto)

- **Caddy** — TLS automático (Let's Encrypt out-of-the-box), config mínima. Ideal
  para empezar rápido y bien.
- **nginx** — madurez, ecosistema, control fino. El estándar de facto.
- **Traefik** — descubrimiento dinámico con Docker/labels; brilla con Compose/varios
  servicios que cambian.

## 2. Caddy (TLS sin fricción)

`/etc/caddy/Caddyfile`:
```
app.midominio.com {
    encode zstd gzip
    reverse_proxy 127.0.0.1:3000
    header {
        Strict-Transport-Security "max-age=31536000; includeSubDomains"
        X-Content-Type-Options "nosniff"
        Referrer-Policy "strict-origin-when-cross-origin"
    }
}
```
`systemctl reload caddy` — obtiene y renueva el certificado solo.

## 3. nginx + certbot

```nginx
server {
    listen 443 ssl http2;
    server_name app.midominio.com;
    ssl_certificate     /etc/letsencrypt/live/app.midominio.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/app.midominio.com/privkey.pem;
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    location / { proxy_pass http://127.0.0.1:3000; proxy_set_header Host $host; }
}
server { listen 80; server_name app.midominio.com; return 301 https://$host$request_uri; }
```
```bash
certbot --nginx -d app.midominio.com         # emite + configura renovación
systemctl list-timers | grep certbot         # verifica el timer de renovación
```

## 4. Verificación TLS (evidencia)

- `curl -I https://app.midominio.com` → 200 + HSTS.
- Renovación: `certbot renew --dry-run` sin error.
- Meta: **A/A+** en SSL Labs; TLS 1.2+ únicamente.

## 5. DNS y dominios

- Registros `A`/`AAAA` → IP del host; `CNAME` para subdominios. TTL bajo durante
  migraciones.
- Rate-limit en el proxy para endpoints sensibles (login, API).

## 6. Email deliverability (si el box envía correo)

- **SPF** (`v=spf1 ...`), **DKIM** (firma + registro TXT), **DMARC**
  (`_dmarc` con política). Sin esto, el correo va a spam.
- **rDNS/PTR** del IP alineado con el dominio (lo configura el proveedor del VPS).
- Verifica con `mail-tester.com` o `dig txt`.

## Frontera

Red/edge **a escala** (CDN global, balanceadores gestionados, topología
multi-región) es de `baluarte`. atlas opera el proxy/TLS/DNS/correo **de este host**.
Las **cabeceras de seguridad** y la política TLS mínima las define el cluster de
seguridad; atlas las aplica.

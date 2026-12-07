# Runtime en el host: systemd y contenedores

Dos formas de correr el servicio en un solo host. atlas elige por aislamiento,
reproducibilidad y equipo — no por moda.

## 1. systemd (menos capas)

Para binarios/servicios nativos. Usuario dedicado, sin root, con límites.
`/etc/systemd/system/miapp.service`:
```ini
[Unit]
Description=Mi App
After=network-online.target

[Service]
User=deploy
WorkingDirectory=/opt/miapp
ExecStart=/opt/miapp/server
Restart=on-failure
RestartSec=5
# endurecimiento:
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true
PrivateTmp=true
ReadWritePaths=/opt/miapp/data

[Install]
WantedBy=multi-user.target
```
```bash
systemctl daemon-reload && systemctl enable --now miapp
journalctl -u miapp -f        # logs
```

## 2. Docker / Compose (aislamiento + reproducibilidad)

`docker-compose.yml` single-host, con healthcheck, límites y restart:
```yaml
services:
  app:
    image: miapp:1.4.2           # tag inmutable, nunca :latest en prod
    restart: unless-stopped
    env_file: .env
    ports: ["127.0.0.1:3000:3000"]   # expón solo a localhost; el proxy enruta
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3000/health"]
      interval: 30s
      timeout: 5s
      retries: 3
    deploy:
      resources:
        limits: { cpus: "1.0", memory: 512M }
    logging:
      driver: json-file
      options: { max-size: "10m", max-file: "3" }
```

- **Podman rootless** cuando quieras contenedores sin daemon root.
- Nunca `:latest` en producción: tags inmutables = rollback determinista.
- Expón puertos a `127.0.0.1` y deja que el proxy (ver `proxy-tls-y-redes.md`)
  publique con TLS.

## 3. Reglas

- Arranque automático (`enable` / `restart: unless-stopped`) + healthcheck real.
- Límites de CPU/memoria para que un servicio no tumbe el host.
- Logs rotados (journald o `max-size`), nunca disco lleno por logs.

## Frontera

¿Orquestador (Kubernetes/Nomad) o no? → decisión de `baluarte`. atlas opera el
runtime **single-host**. Si baluarte decide k8s, atlas prepara/opera los nodos
concretos, pero el diseño del clúster es de baluarte.

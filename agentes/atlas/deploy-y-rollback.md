# Deploy con bajo/zero downtime en un host, y rollback

atlas **aterriza** en el servidor la versión que `baluarte` definió entregar, con el
menor downtime posible y un **rollback determinista**. El diseño del pipeline CI/CD
es de baluarte; atlas opera el destino.

## 1. Releases con symlink (binarios/estáticos)

Patrón clásico "capistrano-style": cada versión en su carpeta, un symlink `current`
que se cambia atómicamente.
```
/opt/miapp/
  releases/
    2026-12-06-1430-a1b2c3/
    2026-12-06-1600-d4e5f6/   <- nueva
  current -> releases/2026-12-06-1600-d4e5f6
  shared/  (uploads, .env, logs — persisten entre releases)
```
```bash
ln -sfn /opt/miapp/releases/NEW /opt/miapp/current && systemctl reload miapp
# rollback = apuntar current a la release anterior y reload
ln -sfn /opt/miapp/releases/OLD /opt/miapp/current && systemctl reload miapp
```

## 2. Compose con tags inmutables

```bash
docker compose pull            # trae la imagen del nuevo tag (nunca :latest)
docker compose up -d           # recrea solo lo cambiado; healthcheck decide
# rollback: volver al tag anterior en el compose y 'up -d'
```
Zero-downtime real en un host: proxy delante + dos réplicas + drenado, o
`docker rollout` / recarga del proxy tras healthcheck OK.

## 3. Regla de oro del deploy

1. **Backup/snapshot antes** (ver `backups-y-restore.md`).
2. **Healthcheck** confirma la nueva versión antes de enviarle tráfico.
3. **Migraciones de BD**: coordinación con `andulfo`; backward-compatible primero
   (expand → migrate → contract). atlas no diseña el esquema.
4. **Rollback probado**: la versión anterior sigue disponible y volver a ella es un
   comando.

## 4. Secretos a nivel host

- `.env` con permisos `600`, dueño del servicio, fuera del repo. Nunca en la imagen.
- Para cifrado en reposo: **sops + age** (`sops -d .env.enc > .env`).
- Rotación documentada; no secretos en logs ni en variables visibles en `ps`.

## 5. Evidencia

- Versión servida correcta (`/version` o header), health OK, logs sin errores nuevos,
  y rollback verificado en staging.

## Frontera

- **Qué y cuándo desplegar** en términos de valor → `tompo`; **orden/secuencia** →
  `orquesta`; **estrategia de release (canary/blue-green, ventanas, gates CI/CD)** →
  `baluarte`. atlas ejecuta el deploy **en el host** y garantiza el rollback.
- **Correctitud** del cambio → `certero`; **QA/DoD** → `amado`. atlas no firma esos
  gates; los integra.

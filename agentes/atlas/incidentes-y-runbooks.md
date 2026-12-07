# Incidentes del servidor y runbooks

Cuando el host se cae, se llena, se ralentiza o se sospecha compromiso, atlas
responde **en el servidor concreto**: triage → contención → recuperación →
post-mortem. La coordinación de crisis multi-equipo es de `orquesta`; la
investigación forense/DFIR es de `centinela`.

## 1. Triage rápido (primeros minutos)

```bash
systemctl status miapp          # ¿servicio arriba?
journalctl -u miapp -n 100 --no-pager
df -h                           # ¿disco lleno? causa nº1 de caídas
free -h                         # ¿OOM? dmesg | grep -i oom
uptime                          # load
ss -tulpn                       # ¿puertos esperados?
```
Clasifica: ¿disponibilidad, recurso agotado, seguridad o dependencia externa?

## 2. Causas frecuentes y acción

| Síntoma | Causa típica | Acción |
|---|---|---|
| 5xx / servicio caído | proceso muerto, dependencia caída | `restart` tras ver logs; health |
| Disco 100% | logs sin rotar, backups locales | liberar, rotar, mover offsite |
| OOM / swap | límites mal puestos, fuga | ajustar límites, reiniciar, investigar |
| TLS expirado | renovación fallida | `certbot renew`, revisar timer |
| Lento | CPU/IO saturado, vecino ruidoso | perfilar; si es app → `peakformance` |

## 3. Sospecha de compromiso

- **No destruyas evidencia.** Aísla (firewall/snapshot), preserva logs, y **escala a
  `centinela`** (DFIR) y `destroyer`. atlas contiene y preserva; la investigación y
  el veredicto son del cluster de seguridad. Pentest/validación ofensiva → `cazador`
  con RoE.

## 4. Recuperación

- Desde backup probado (ver `backups-y-restore.md`): restaura, verifica integridad,
  rearranca, confirma health.
- Si el host es irrecuperable: provisiona uno nuevo desde el script baseline
  (`provisioning-y-baseline.md`) y restaura datos. Esto es por qué la reproducibilidad
  importa.

## 5. Post-mortem del host (sin culpa)

- Qué pasó, línea de tiempo, causa raíz, impacto (downtime real), qué lo detectó,
  acciones correctivas y preventivas. Alimenta el runbook.

## 6. Runbook del servidor (vive y se mantiene)

Para cada host: specs y proveedor, cómo entrar (y consola out-of-band), servicios y
puertos, dónde están backups y cómo restaurar, cómo desplegar y hacer rollback,
alertas y a qué canal llegan, contactos. Se escribe **mientras** se opera, no después.

## Frontera

- **Coordinación de crisis multi-equipo / comunicación de estado** → `orquesta`.
- **Forense, detección y veredicto de seguridad** → `centinela`/`destroyer`.
- **Performance de la aplicación** (no del host) → `peakformance`.
atlas es dueño de la **recuperación operativa del servidor**.

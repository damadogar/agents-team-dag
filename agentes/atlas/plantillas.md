# Plantillas reutilizables — atlas

## 1. Runbook del servidor

```markdown
# Runbook — <hostname> (<rol: p. ej. API prod>)
- Proveedor / plan / región: 
- Specs: vCPU / RAM / disco
- IP(s) / dominios:
- Acceso: usuario SSH, puerto, ruta de la clave; **consola out-of-band**: <cómo>
- Servicios y puertos: 
- Reverse proxy / TLS: <nginx|Caddy|Traefik> · dominios · renovación
- Runtime: <systemd units | compose> · cómo arrancar/parar/logs
- Despliegue: <comando> · **Rollback**: <comando>
- Backups: herramienta, destino offsite, horario, **último restore probado**: <fecha>
- Observabilidad: <herramienta/URL> · alertas → canal <...>
- Secretos: dónde viven, cómo rotarlos
- Contactos / escalamiento:
```

## 2. Plan de cambio con reversión (obligatorio antes de tocar prod)

```markdown
## Cambio: <qué> en <host>
- Motivo / origen: <handoff de baluarte | directo>
- Red de seguridad: [ ] 2ª sesión SSH  [ ] snapshot/backup previo  [ ] consola OOB
- Pasos:
  1. ...
- Cómo deshacer (rollback): ...
- Evidencia esperada: <salida/health/scan>
- ¿Requiere confirmación humana? (destructivo/prod): Sí/No
```

## 3. Política de backup (resumen operativo)

```markdown
- Rutas respaldadas: /etc, /opt/<app>/data, /home/deploy  (BD lógica → andulfo)
- Herramienta: restic|borg · Repo/destino offsite: <...>
- Retención: 7d / 4w / 6m · Cifrado: sí (llave fuera del host)
- Horario: systemd timer <...>
- Restore drill: cada <N> · Último: <fecha> · RTO medido: <min>
```

## 4. Handoff (usa la canónica de TEAM-PROTOCOL §3)

```markdown
## Handoff → atlas
- Tarea: aterrizar/operar <qué> en <host>
- Outcome esperado: <servicio arriba / host endurecido / restaurado>, criterio de hecho
- Contexto: <problema/objetivo/estado>
- Restricciones técnicas (eneida): <contratos/puertos/dominios que no cambian>
- Baseline de seguridad (destroyer/centinela): <controles a aplicar>
- Dependencias: <datos andulfo / release baluarte>
- Ventana / confianza: <rango>
- Gates: seguridad=destroyer/centinela, calidad=amado, datos=andulfo
- Validación de regreso: <evidencia que se revisará>
```

## 5. Inventario de rescate (modo B)

```markdown
| Área | Hallazgo | Severidad | Acción | Dueño del gate |
|---|---|---|---|---|
| SSH | root+password habilitado | Alta | key-only, deshabilitar root | destroyer |
| Backups | inexistentes | Alta | restic + restore drill | atlas (+andulfo datos) |
| TLS | expirado | Media | certbot + timer | atlas |
```

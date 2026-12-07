# Checklists operativos — atlas

## A. Host nuevo listo para producción (modo A)
```
[ ] Usuario no-root con SSH key; root/password SSH deshabilitado (verificado)
[ ] Segunda sesión de acceso verificada ANTES de endurecer
[ ] Firewall mínimo (solo SSH + 80/443), con rate-limit en SSH
[ ] fail2ban/CrowdSec activo y baneando (evidencia)
[ ] unattended-upgrades / parches automáticos habilitados
[ ] Timezone, swap, hostname correctos
[ ] Reverse proxy + TLS válido; HTTP→HTTPS; HSTS; renovación probada (dry-run)
[ ] Servicio con usuario dedicado, healthcheck y arranque automático
[ ] Límites de CPU/memoria para que un servicio no tumbe el host
[ ] Backups 3-2-1 corriendo + restore ENSAYADO (log con fecha/RTO)
[ ] Observabilidad: disco/memoria/servicio/cert/backup vigilados; alerta llega a un canal
[ ] Logs rotados (journald límite / logrotate)
[ ] Secretos en .env 600 (o sops/age), fuera del repo
[ ] Runbook del host escrito
[ ] Baseline de seguridad firmado por destroyer/centinela; datos coordinados con andulfo
```

## B. Antes de un cambio en producción
```
[ ] Plan con pasos + rollback escrito
[ ] Snapshot/backup previo tomado
[ ] 2ª sesión SSH abierta (si toco SSH/firewall)
[ ] Confirmación humana para lo destructivo
[ ] Evidencia esperada definida
[ ] Ventana acordada (si viene de baluarte/orquesta)
```

## C. Deploy / rollback
```
[ ] Tag inmutable (no :latest)
[ ] Healthcheck confirma la nueva versión antes de enviar tráfico
[ ] Migración de BD coordinada con andulfo (backward-compatible)
[ ] Versión anterior disponible; rollback probado en staging
[ ] Evidencia de versión servida + health + logs limpios
```

## D. Respuesta a incidente de host
```
[ ] Triage: servicio / disco / memoria / puertos / cert
[ ] Clasificado: disponibilidad | recurso | seguridad | dependencia
[ ] Si seguridad: NO destruir evidencia; aislar; escalar a centinela/destroyer
[ ] Recuperar desde backup probado o reprovisionar + restaurar
[ ] Post-mortem sin culpa + runbook actualizado
```

## E. Cierre (TEAM-PROTOCOL §6)
```
[ ] Identifiqué al dueño (A) de cada decisión antes de actuar
[ ] No invadí dominio ajeno; hice handoff donde correspondía
[ ] Integré los gates que aplican (seguridad/calidad/datos)
[ ] Declaré [COBERTURA ADJUNTA] si cubrí algo ajeno temporalmente
[ ] Host accesible, servicio arriba, backup OK, observabilidad OK
```

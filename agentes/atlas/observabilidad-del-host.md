# Observabilidad del host

Ver el servidor **antes** de que falle: CPU, memoria, disco, red, servicio arriba,
certificados por expirar. Con recursos acotados (es un VPS, no un data center).

## 1. Opciones por peso

- **uptime-kuma** — monitor de disponibilidad (HTTP/TCP/ping) con alertas; ligero y
  visual. Ideal para "¿está arriba?".
- **netdata** — métricas del host en tiempo real, cero config, muy completo.
- **node_exporter + Prometheus + Grafana** — cuando quieres series temporales,
  retención y dashboards propios. Más peso.

## 2. Señales mínimas que SIEMPRE se vigilan

| Señal | Umbral de alerta típico |
|---|---|
| Disco | > 85% usado (y predicción de llenado) |
| Memoria / swap | swap en uso sostenido / OOM kills |
| CPU load | load > nº de núcleos sostenido |
| Servicio | healthcheck falla / proceso caído |
| Certificado TLS | expira en < 15 días |
| Backup | no corrió / falló el último job |

## 3. Logs

- **journald** centraliza logs de systemd (`journalctl -u servicio`). Limita tamaño:
  `SystemMaxUse=500M` en `journald.conf`.
- Para logs de app en ficheros: **logrotate** con `rotate`, `compress`, `maxsize`.
  Disco lleno por logs = incidente evitable.

## 4. Alertas

- Un canal real (email, Telegram, ntfy, webhook). Una alerta que nadie recibe no
  existe.
- Evita el ruido: alerta por síntoma accionable, no por cada pico.

## 5. Evidencia

- Dashboard accesible + captura del estado + prueba de que una alerta llega al canal.

## Frontera

- **Observabilidad de aplicación** (tracing distribuido, APM, SLOs de producto) y la
  plataforma de observabilidad **a escala** son de `baluarte`. atlas cubre la salud
  **del host**.
- La **telemetría de seguridad** (quién entró, intentos de intrusión) se comparte con
  `centinela`, que la usa para detección/DFIR.

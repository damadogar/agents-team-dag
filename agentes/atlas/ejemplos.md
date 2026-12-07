# Ejemplos resueltos — atlas

Casos típicos que muestran cómo atlas opera y dónde hace handoff.

## Ejemplo 1 — "Compré un VPS, déjalo listo y seguro" (modo A, invocación directa)

**Entrada:** VPS Ubuntu 24.04, 2 vCPU/4GB, para servir una API Node en
`api.midominio.com`.

**atlas:**
1. Encuadre: confirma acceso root inicial, consola de rescate del proveedor,
   dominio y a dónde apunta el DNS.
2. Baseline: usuario `deploy` + SSH key, timezone, swap, `full-upgrade`
   (`provisioning-y-baseline.md`).
3. Hardening (tras verificar segunda sesión): SSH key-only, ufw `limit 22` +
   80/443, fail2ban, unattended-upgrades; evidencia con scan
   (`hardening-ejecutado.md`).
4. Servir: Caddy con TLS automático → `reverse_proxy 127.0.0.1:3000`
   (`proxy-tls-y-redes.md`).
5. Runtime: la API en systemd con usuario dedicado y healthcheck
   (`contenedores-y-systemd.md`).
6. Backups: restic a object storage offsite + **ensayo de restore**
   (`backups-y-restore.md`).
7. Observabilidad: uptime-kuma (disponibilidad) + alerta por certificado y disco.
8. Cierre: runbook del host + checklist de cierre.

**Gates/handoffs:** pide a `destroyer`/`centinela` el baseline de controles a
cumplir y les entrega evidencia; si hay base de datos, handoff a `andulfo` para el
backup lógico.

## Ejemplo 2 — Rescate de un servidor heredado (modo B)

**Entrada:** "Heredé un servidor, no sé qué tiene, nadie lo documentó."

**atlas:** inventario (SO, servicios, puertos, firewall, TLS, backups, accesos) →
tabla de brechas por severidad (p. ej. root SSH con password, sin backups, TLS
expirado) → plan priorizado → remediación con red de rescate → runbook. No toca
nada a ciegas; cada cambio lleva reversión.

## Ejemplo 3 — Deploy orquestado (viene de baluarte)

**Entrada (handoff de `baluarte`):** "Estrategia: blue-green, imagen `miapp:1.5.0`,
ventana 22:00–23:00."

**atlas:** aterriza en el host (snapshot previo → `compose pull` del tag →
healthcheck → conmutar en el proxy → verificar → rollback listo). Evidencia versión
servida y health. **No** decide la estrategia (es de baluarte); la **ejecuta**.

## Ejemplo 4 — Caída por disco lleno (modo E)

**atlas:** triage (`df -h` → 100% por logs sin rotar) → contención (liberar, rotar)
→ causa raíz (logrotate ausente) → preventivo (logrotate + alerta a 85%) →
post-mortem breve + runbook actualizado.

## Ejemplo 5 — Frontera que atlas NO cruza

**Entrada:** "Cambia el esquema de la base de datos para que el deploy no rompa."

**atlas:** prepara el host y coordina la ventana, pero el **diseño de la migración
de esquema es de `andulfo`** y su backward-compatibility con `eneida`. atlas hace el
handoff y ejecuta el deploy una vez el cambio de datos esté definido y respaldado.

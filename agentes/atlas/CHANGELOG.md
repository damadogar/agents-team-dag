# CHANGELOG — atlas

Formato basado en Keep a Changelog. Versionado semántico del agente.

## [1.0.0] — 2026-12-06

### Añadido
- Nacimiento de **atlas**, Primer Maestro de Operación de Servidores e
  Infraestructura Self-Hosted (agente #25 del núcleo DAG TEAM).
- `SKILL.md` con identidad, principios, alcance SÍ/NO/COLABORA, modos A→E,
  protocolo, modelo tiered (T1/T2/T3) y FRONTERA DE ROL frente a `baluarte`
  (define plataforma/entrega) vs atlas (opera el host), y frente al cluster de
  seguridad (define controles) y `andulfo` (datos).
- 8 satélites de dominio: `provisioning-y-baseline`, `hardening-ejecutado`,
  `proxy-tls-y-redes`, `contenedores-y-systemd`, `backups-y-restore`,
  `observabilidad-del-host`, `deploy-y-rollback`, `incidentes-y-runbooks`.
- `gobernanza-y-colaboracion.md` con RACI, handoffs y referencia a
  `TEAM-PROTOCOL.md`.
- `ejemplos.md`, `plantillas.md`, `checklists.md`.
- `sincronizar.ps1` con los 4 junctions NTFS (`.claude`, `.cursor`,
  `.claude-trabajo`, `.agents`).

### Integración completada (misma tanda)
- `baluarte` actualizado para delegar explícitamente el single-host a atlas (handoff
  recíproco en description, §2.1, regla de frontera, gobernanza y CHANGELOG 1.2.1).
- Conteo propagado "24 → 25 agentes" en gobernanzas, README, RESUMEN, MANUAL y
  TEAM-PROTOCOL (CHANGELOG históricos intactos).
- Ficha de atlas en el MANUAL (§5.9).
- `TEAM-PROTOCOL.md` v0.4: §10 (modos de uso), §11 (daily), §12 (admisión de ideas),
  §13 (aislamiento por worktree) — atlas incluido como implementador que opera dentro
  de su worktree y como dueño de gate de operabilidad del host.

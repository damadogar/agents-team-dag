# Backups del host y ensayos de restore

Principio no negociable: **un backup no existe hasta que se restaura**. Toda
política incluye un **ensayo de restore** documentado y periódico.

## 1. Regla 3-2-1

- **3** copias de los datos, **2** medios distintos, **1** copia **offsite** (fuera
  del VPS: otro proveedor, object storage, otra región).

## 2. restic (simple, dedup, cifrado, multi-backend)

```bash
export RESTIC_REPOSITORY="s3:https://s3.ejemplo.com/mi-bucket"
export RESTIC_PASSWORD_FILE="/root/.restic-pass"   # permisos 600
restic init
# backup de rutas del host (NO el backup lógico de BD: eso lo define andulfo)
restic backup /etc /opt/miapp/data /home/deploy --exclude-caches
restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune
```
Programa con un **systemd timer** (preferible a cron por logging y dependencias).

## 3. borg (maduro, muy eficiente)

Alternativa equivalente; `borg create ... && borg prune ...`. Elige uno y sé
consistente.

## 4. ENSAYO DE RESTORE (lo que casi nadie hace)

```bash
restic snapshots                       # confirma que hay copias recientes
restic restore <snapshot-id> --target /tmp/restore-test
# verifica integridad de lo restaurado (hashes, arrancar el servicio en staging)
restic check --read-data-subset=10%    # verifica el repositorio
```
Documenta: fecha del ensayo, qué snapshot, tiempo de restore (RTO real), resultado.
Si no hay log de restore, **no hay backup**.

## 5. Snapshots del proveedor (complementan, no sustituyen)

Los snapshots del VPS son rápidos para rollback de todo el disco, pero viven en el
mismo proveedor → no cuentan como el "1" offsite. Úsalos como red adicional, no como
backup único.

## 6. Cifrado y secretos

- Repos cifrados (restic/borg lo hacen). La contraseña del repo vive fuera del host
  respaldado (si pierdes el host, no pierdas la llave).

## Frontera

- **Datos de la base de datos:** el backup **lógico** (dump consistente,
  point-in-time, RTO/RPO de datos) lo define **`andulfo`**. atlas aporta el host, el
  almacenamiento y el transporte offsite, y respalda ficheros del sistema y de la
  app.
- **Estrategia de continuidad/DR a escala** (multi-región, failover) es de
  `baluarte`. atlas ejecuta el backup/restore **de este servidor**.

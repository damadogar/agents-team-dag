# Provisioning y baseline del host

Objetivo: que un host nuevo quede con una **base reproducible y mínima** antes de
servir nada. Prefiere siempre un script (cloud-init / Ansible / bash idempotente) a
pasos manuales irrepetibles.

## 1. Primer contacto (antes de tocar nada)

- Confirma proveedor, región, distro, recursos (vCPU/RAM/disco), IP, y si hay
  **consola out-of-band** (rescue console del proveedor). Esa consola es tu red de
  seguridad si pierdes SSH.
- Toma el estado inicial: `uname -a`, `cat /etc/os-release`, `df -h`, `free -h`,
  `ip a`, `ss -tulpn`.

## 2. Usuario, SSH y sudo (nunca operar como root a diario)

```bash
# crear usuario administrador con clave pública (ejecutar como root la primera vez)
adduser --disabled-password --gecos "" deploy
usermod -aG sudo deploy           # Debian/Ubuntu (en RHEL: wheel)
install -d -m700 /home/deploy/.ssh
# pega la clave pública del admin:
printf '%s\n' "ssh-ed25519 AAAA... tu-clave" > /home/deploy/.ssh/authorized_keys
chmod 600 /home/deploy/.ssh/authorized_keys
chown -R deploy:deploy /home/deploy/.ssh
```

> Verifica que puedes entrar como `deploy` en **otra sesión** antes de endurecer SSH
> (ver `hardening-ejecutado.md`). Nunca cierres tu única puerta.

## 3. Baseline del SO

```bash
timedatectl set-timezone America/Bogota     # ajusta a tu zona
localectl set-locale LANG=es_ES.UTF-8        # o la que uses
apt update && apt -y full-upgrade            # Debian/Ubuntu
# swap si la RAM es pequeña (ej. 2G):
fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab
```

- Hostname y `/etc/hosts` coherentes: `hostnamectl set-hostname mi-host`.
- Reloj sincronizado (`systemd-timesyncd` o `chrony`).

## 4. Reproducibilidad (lo que de verdad importa)

- Deja el baseline en **cloud-init** (ideal: se aplica al crear el VPS) o en un
  playbook de **Ansible** / script bash versionado. Meta: poder reconstruir el host
  desde cero sin memoria tribal.
- Documenta en el runbook: proveedor, specs, qué script lo levantó, dónde vive.

## Frontera

- La **topología** (cuántos hosts, multi-región, ¿k8s?) es de `baluarte`. atlas
  provisiona el/los host(s) que esa estrategia pida.
- El **baseline de seguridad** (qué endurecer y a qué nivel) lo define
  `destroyer`/`centinela`; atlas lo ejecuta en `hardening-ejecutado.md`.

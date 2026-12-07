# Hardening ejecutado

atlas **ejecuta y evidencia** el endurecimiento del host. El *qué* y el *umbral*
los **definen** `destroyer`/`centinela` (y `sello` para cumplimiento); atlas los
aplica y entrega prueba + retest. Regla de oro: **nunca te dejes fuera del servidor**
— abre una segunda sesión SSH antes de tocar SSH o firewall.

## 1. SSH endurecido

`/etc/ssh/sshd_config.d/99-hardening.conf`:
```
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
AllowUsers deploy
X11Forwarding no
MaxAuthTries 3
LoginGraceTime 20
```
```bash
sshd -t && systemctl reload ssh   # valida ANTES de recargar; -t evita dejarte fuera
```

## 2. Firewall (elige uno)

**ufw (simple):**
```bash
ufw default deny incoming
ufw default allow outgoing
ufw limit 22/tcp         # o tu puerto SSH, con rate-limit
ufw allow 80,443/tcp
ufw enable
```
**nftables (explícito/potente):** tabla `inet filter` con política `drop` de
entrada, permitir `lo`, estados `established,related`, SSH con `limit`, 80/443.

## 3. Fuerza bruta e intrusión

- **fail2ban** (jail `sshd`) o **CrowdSec** (comunidad + bouncers). Verifica baneos
  reales: `fail2ban-client status sshd`.

## 4. Parches automáticos

```bash
apt -y install unattended-upgrades
dpkg-reconfigure -plow unattended-upgrades   # habilita seguridad automática
```

## 5. Endurecimiento de kernel (sysctl)

`/etc/sysctl.d/99-hardening.conf`: `net.ipv4.conf.all.rp_filter=1`,
`net.ipv4.icmp_echo_ignore_broadcasts=1`, `net.ipv4.conf.all.accept_redirects=0`,
`kernel.kptr_restrict=2`, etc. Aplica con `sysctl --system`.

## 6. Evidencia y retest (obligatorio)

- SSH: `ssh -o PasswordAuthentication=yes user@host` **debe** rechazar.
- Puertos: `ss -tulpn` y un scan externo (`nmap`) muestran solo lo esperado.
- Entrega la salida como prueba. Para validación ofensiva real → `cazador` **con
  RoE firmado**. Para firmar que el baseline se cumplió → `destroyer`/`centinela`.

## Frontera

atlas **no define** qué controles son obligatorios ni el modelo de amenazas (eso es
del cluster de seguridad). atlas los **implementa**, los **prueba** y entrega
evidencia. Si un control pedido dejaría el host inoperable, lo señala y escala, no
lo omite en silencio.

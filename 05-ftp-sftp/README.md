# Lab 05 — Transferencia de archivos: FTP y SFTP

## 🎯 Objetivo
Montar un servidor **FTP** y otro **SFTP** en Ubuntu Server, probar los dos desde un cliente **Windows** y un cliente **Linux**, y comparar su seguridad.

## 🖥️ Entorno
| Equipo | Rol | IP |
|---|---|---|
| Ubuntu Server | Servidor FTP (vsftpd) y SFTP (OpenSSH) | 192.168.56.10 |
| Windows 10/11 | Cliente: FileZilla / WinSCP / `ftp` / `sftp` en CMD | 192.168.56.20 |
| Ubuntu Desktop | Cliente: `ftp`, `sftp`, Nautilus | 192.168.56.30 |

---

## 5.1 Servidor FTP con vsftpd

```bash
sudo apt install -y vsftpd
sudo cp /etc/vsftpd.conf /etc/vsftpd.conf.bak
sudo cp config/vsftpd.conf /etc/vsftpd.conf

# Usuario de prueba, sin shell de login
sudo useradd -m -s /usr/sbin/nologin ftpuser
sudo passwd ftpuser
echo "/usr/sbin/nologin" | sudo tee -a /etc/shells     # vsftpd exige que la shell esté listada
echo "ftpuser" | sudo tee /etc/vsftpd.userlist

# Carpeta de subida dentro del chroot (la raíz del chroot no debe ser escribible)
sudo mkdir -p /home/ftpuser/archivos
sudo chown root:root /home/ftpuser && sudo chmod 755 /home/ftpuser
sudo chown ftpuser:ftpuser /home/ftpuser/archivos

sudo ufw allow 20:21/tcp && sudo ufw allow 40000:40100/tcp
sudo systemctl restart vsftpd && systemctl status vsftpd --no-pager
```
Configuración completa: [`config/vsftpd.conf`](./config/vsftpd.conf).

**Pruebas**
```bash
# Linux
ftp 192.168.56.10            # login con ftpuser → cd archivos → put prueba.txt → ls → get prueba.txt
```
```bat
:: Windows (CMD)
ftp 192.168.56.10
```
En Windows también con **FileZilla**: Host `192.168.56.10`, puerto 21, modo pasivo.

---

## 5.2 Servidor SFTP con OpenSSH (chroot)

SFTP **no necesita otro software**: es un subsistema de SSH. Creo un grupo de usuarios que **solo** pueden usar SFTP, encerrados en su carpeta.

```bash
sudo groupadd sftpusers
sudo useradd -m -g sftpusers -s /usr/sbin/nologin sftpuser
sudo passwd sftpuser

sudo mkdir -p /srv/sftp/sftpuser/subidas
sudo chown root:root /srv/sftp/sftpuser && sudo chmod 755 /srv/sftp/sftpuser
sudo chown sftpuser:sftpusers /srv/sftp/sftpuser/subidas

sudo cp config/sshd-sftp.conf /etc/ssh/sshd_config.d/sftp.conf
sudo sshd -t && sudo systemctl restart ssh
```
Configuración: [`config/sshd-sftp.conf`](./config/sshd-sftp.conf).

**Pruebas**
```bash
# Linux y Windows (OpenSSH viene incluido en Windows 10/11)
sftp sftpuser@192.168.56.10
sftp> cd subidas
sftp> put informe.pdf
sftp> ls -l
sftp> get informe.pdf
ssh sftpuser@192.168.56.10      # → "This service allows sftp connections only."
```
En Windows también con **WinSCP** o **FileZilla** (protocolo SFTP, puerto 22).

---

## 🔍 FTP y SFTP comparados

| | FTP | SFTP |
|---|---|---|
| Puerto | 21 (control) + 20 o pasivos (datos) | 22 |
| Cifrado | ❌ Usuario, contraseña y archivos en **texto plano** | ✅ Todo cifrado por SSH |
| Firewall | Complicado (puertos dinámicos) | Un solo puerto |
| Autenticación | Usuario/contraseña | Contraseña o **llaves SSH** |

> 🔎 **Comprobación con Wireshark:** al capturar una sesión FTP se ven en claro los comandos `USER ftpuser` y `PASS ...`. En SFTP solo aparece tráfico SSH cifrado. Por eso FTP plano no se debe usar fuera de un laboratorio. Si hace falta FTP, se usa **FTPS** (FTP sobre TLS, `ssl_enable=YES` en vsftpd).

## 🔒 Hardening aplicado
- `anonymous_enable=NO` y lista blanca de usuarios (`userlist_deny=NO`).
- **chroot**: cada usuario queda encerrado en su carpeta y no puede navegar por el sistema.
- Usuarios con shell `nologin`: no pueden abrir una terminal.
- Rango de puertos pasivos fijo, para abrir solo eso en el firewall.
- SFTP con `ForceCommand internal-sftp`, sin reenvío de puertos ni X11.

---

[⬅️ Volver al índice](../README.md)

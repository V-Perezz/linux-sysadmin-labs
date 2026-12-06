# Lab 01 — Instalación de distribuciones Linux e hipervisor

## 🎯 Objetivo
Instalar y dejar listas para trabajar las distribuciones que se usan en servidores de las dos grandes familias (**RHEL** y **Debian**), con y sin entorno gráfico, además de un **hipervisor tipo 1** (Proxmox VE).

| # | Sistema | Perfil de instalación | Familia |
|---|---|---|---|
| 1.1 | CentOS Stream 10 | Server (sin GUI) | RHEL |
| 1.2 | CentOS Stream 9 | Server with GUI | RHEL |
| 1.3 | Ubuntu Server LTS | Minimal / estándar + OpenSSH | Debian |
| 1.4 | Ubuntu Desktop LTS | Escritorio GNOME | Debian |
| 1.5 | Proxmox VE | Hipervisor bare-metal (anidado en VM) | Debian |

## 🖥️ Recursos de las VMs

| VM | vCPU | RAM | Disco | Red |
|---|---|---|---|---|
| CentOS Stream 10 Server | 2 | 2 GB | 20 GB | NAT |
| CentOS Stream 9 GUI | 2 | 4 GB | 30 GB | NAT |
| Ubuntu Server | 2 | 2 GB | 25 GB | NAT + Host-only |
| Ubuntu Desktop | 2 | 4 GB | 30 GB | NAT |
| Proxmox VE | 4 | 8 GB | 64 GB | Bridge / NAT, **virtualización anidada activada** |

## 🛠️ Puntos clave de cada instalador

**CentOS Stream (Anaconda)**
- *Software Selection*: `Server` para 1.1 y `Server with GUI` para 1.2.
- *Installation Destination*: particionado automático (LVM con `/`, `/boot` y swap), o manual si se quiere separar `/var` y `/home`.
- *Root password*: lo dejo bloqueado y creo un usuario administrador (miembro de `wheel`).
- *KDUMP* desactivado en VMs con poca RAM.

**Ubuntu Server (Subiquity)**
- Marcar **Install OpenSSH server** para administrar por SSH desde el principio.
- Disco: *Use an entire disk* con LVM.
- No instalar snaps adicionales.

**Proxmox VE**
- Antes de arrancar la VM, activar **Intel VT-x/EPT o AMD-V/RVI** en las opciones del procesador (VMware), o `ExposeVirtualizationExtensions` en Hyper-V (ver [Lab 09](../09-virtualizacion/)).
- Definir FQDN (`pve.lab.local`), IP estática, gateway y DNS.
- Panel web en `https://IP:8006`.

## ✅ Post-instalación (checklist)

```bash
# Ubuntu / Debian
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y vim curl net-tools htop
sudo timedatectl set-timezone America/Santo_Domingo
sudo hostnamectl set-hostname srv-ubuntu
sudo ufw allow OpenSSH && sudo ufw enable

# CentOS Stream / RHEL
sudo dnf upgrade -y
sudo dnf install -y vim curl bash-completion
sudo timedatectl set-timezone America/Santo_Domingo
sudo hostnamectl set-hostname srv-centos
sudo systemctl enable --now firewalld
```

### Verificación
```bash
cat /etc/os-release        # distribución y versión
hostnamectl                # hostname, kernel, virtualización detectada
ip -br a                   # interfaces y direcciones
systemctl --failed         # servicios con errores
```

## 🔍 Diferencias que noté

| Aspecto | Familia RHEL (CentOS) | Familia Debian (Ubuntu) |
|---|---|---|
| Gestor de paquetes | `dnf` / `rpm` | `apt` / `dpkg` |
| Firewall por defecto | `firewalld` | `ufw` (frontend de nftables/iptables) |
| Control de acceso obligatorio | **SELinux** (enforcing) | **AppArmor** |
| Grupo de administradores | `wheel` | `sudo` |
| Nombre de los servicios | `httpd`, `named` | `apache2`, `bind9` |

## 🔒 Seguridad
- Instalar **solo lo necesario**: un servidor sin GUI tiene menos superficie de ataque.
- No usar `root` directamente; trabajar con `sudo`.
- Actualizar el sistema justo después de instalar.
- **No desactivar SELinux** para "que funcione": se ajustan los contextos y booleanos.

---

[⬅️ Volver al índice](../README.md)

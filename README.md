<p align="center"><img src="./assets/banner.svg" alt="Linux SysAdmin Labs" width="100%"></p>

Laboratorios de **administración de sistemas Linux** que hice en la materia *Sistemas Operativos 3* del Tecnólogo en Ciberseguridad (ITLA): desde instalar distribuciones hasta montar servidores web con HTTPS, FTP/SFTP, correo, DNS, DHCP, contenedores Docker y virtualización.

Cada laboratorio es una **guía técnica reproducible** con objetivo, entorno, pasos, archivos de configuración, pruebas de verificación, problemas frecuentes y **notas de seguridad** (hardening), porque mi enfoque es la ciberseguridad.

## 📚 Laboratorios

| # | Laboratorio | Temas | Distro |
|---|---|---|---|
| 01 | [Instalación de distribuciones e hipervisor](./01-instalacion-distros/) | CentOS Stream 9/10, Ubuntu Server/Desktop, Proxmox VE | Varias |
| 02 | [Administración de archivos desde la terminal](./02-administracion-archivos/) | mkdir, cp, mv, rm, vim, nano, find, grep | Ubuntu / CentOS |
| 03 | [Discos, particiones y recuperación de arranque](./03-particiones-fstab/) | fdisk, mkfs, UUID, `/etc/fstab`, emergency mode | Ubuntu Server |
| 04 | [Servidores web con HTTPS](./04-servidores-web-https/) | Apache, Nginx y Python con TLS y certificado autofirmado | Ubuntu Server |
| 05 | [Transferencia de archivos FTP y SFTP](./05-ftp-sftp/) | vsftpd, OpenSSH `internal-sftp`, chroot, clientes Windows y Linux | Ubuntu Server |
| 06 | [Servidor de correo local](./06-servidor-correo/) | Postfix (SMTP), Dovecot (IMAP), Maildir, 2 usuarios | Ubuntu Server |
| 07 | [Servicios de red: DNS y DHCP](./07-dns-dhcp/) | BIND9 (zona directa e inversa), ISC DHCP | Ubuntu Server |
| 08 | [Contenedores con Docker](./08-docker/) | Docker Engine, Docker Compose, juego, inventario, web y correo | Ubuntu Server |
| 09 | [Virtualización](./09-virtualizacion/) | KVM/QEMU + virt-manager, Proxmox VE, VirtIO, virtualización anidada | Ubuntu / Proxmox |

## 🗺️ Entorno de laboratorio

```
                 ┌──────────────── Host (Windows) ────────────────┐
                 │   VMware Workstation / Hyper-V                  │
                 │                                                 │
                 │  ┌────────────┐ ┌────────────┐ ┌─────────────┐  │
                 │  │ Ubuntu     │ │ CentOS     │ │ Proxmox VE  │  │
                 │  │ Server     │ │ Stream     │ │ (anidado)   │  │
                 │  │ servicios  │ │ 9 / 10     │ │  └ Windows  │  │
                 │  └─────┬──────┘ └─────┬──────┘ └──────┬──────┘  │
                 │        └────── red NAT / host-only ───┘         │
                 └─────────────────────────────────────────────────┘
```

## 🧰 Habilidades

- Instalación y post-instalación de servidores Linux (familias **Debian** y **RHEL**)
- Gestión de archivos, permisos, búsqueda y edición desde la CLI
- Almacenamiento: particiones, sistemas de archivos, montaje persistente y **recuperación de un arranque roto**
- Servicios: **Apache, Nginx, vsftpd, OpenSSH/SFTP, Postfix, Dovecot, BIND9, ISC DHCP**
- **TLS/HTTPS** con OpenSSL
- **Docker y Docker Compose**
- Virtualización con **KVM, Proxmox VE y Hyper-V** (virtualización anidada)
- Hardening básico: firewall (UFW / firewalld), chroot, cifrado en tránsito, mínimo privilegio

## ⚠️ Nota
Son entornos de laboratorio aislados. Dominios, IPs y usuarios son de práctica (`lab.local`, `192.168.56.0/24`) y **ninguna contraseña real** aparece en los archivos.

## 👤 Autor
**Victor Manuel Pérez Féliz** — Full-Stack Developer y estudiante de Ciberseguridad (ITLA)
[Portafolio](https://portafoliovp.netlify.app) · [LinkedIn](https://linkedin.com/in/victormperezfeliz) · [Labs de redes](https://github.com/V-Perezz/enterprise-networking-labs)

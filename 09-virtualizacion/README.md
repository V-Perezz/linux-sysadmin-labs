# Lab 09 — Virtualización: Windows sobre Ubuntu y sobre Proxmox

## 🎯 Objetivo
Virtualizar **Windows** con dos hipervisores Linux distintos y comparar los enfoques:

| # | Escenario | Hipervisor | Tipo |
|---|---|---|---|
| 9.1 | Windows en Ubuntu | **KVM/QEMU** + virt-manager | Tipo 1 integrado en el kernel (se usa desde un escritorio) |
| 9.2 | Windows en Proxmox | **Proxmox VE** (KVM + interfaz web) | Tipo 1 bare-metal |

## 🧱 Entorno: virtualización anidada en Hyper-V
Hice el laboratorio dentro de VMs de **Hyper-V** en Windows. Para que un hipervisor corra *dentro* de una VM, hay que exponerle las extensiones de virtualización del procesador:

```powershell
# PowerShell como administrador en el host, con la VM apagada
Set-VMProcessor -VMName "Ubuntu-KVM"  -ExposeVirtualizationExtensions $true
Set-VMProcessor -VMName "Proxmox-VE"  -ExposeVirtualizationExtensions $true
# Permitir que las VMs anidadas salgan a la red
Get-VMNetworkAdapter -VMName "Proxmox-VE" | Set-VMNetworkAdapter -MacAddressSpoofing On
```

```
Windows (host) ─ Hyper-V
   ├── VM Ubuntu Desktop ─ KVM/QEMU ─ VM Windows      (9.1)
   └── VM Proxmox VE     ─ KVM      ─ VM Windows      (9.2)
```

---

## 9.1 Windows sobre Ubuntu con KVM

```bash
# ¿El CPU expone virtualización a esta VM?
egrep -c '(vmx|svm)' /proc/cpuinfo        # > 0
sudo apt install -y cpu-checker && kvm-ok  # "KVM acceleration can be used"

sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-clients bridge-utils virt-manager ovmf swtpm
sudo usermod -aG libvirt,kvm $USER        # cerrar sesión y volver a entrar
sudo systemctl enable --now libvirtd
virsh list --all
```

**Crear la VM en virt-manager**
1. *New VM → Local install media* → ISO de Windows.
2. 4 GB de RAM, 2 vCPU y disco de 60 GB.
3. *Customize before install*:
   - Firmware **UEFI** (OVMF) y un dispositivo **TPM 2.0 emulado** (swtpm): Windows 11 los exige.
   - Disco y red con bus **VirtIO** para mejor rendimiento, más la ISO de drivers `virtio-win` como segundo CD-ROM.
4. Durante la instalación: *Load driver* → `viostor` para que aparezca el disco.

Equivalente por línea de comandos:
```bash
virt-install --name win-lab --memory 4096 --vcpus 2 \
  --disk size=60,bus=virtio --cdrom ~/ISOs/Windows.iso \
  --disk ~/ISOs/virtio-win.iso,device=cdrom \
  --network network=default,model=virtio \
  --os-variant win11 --boot uefi --tpm backend.type=emulator,model=tpm-crb
```

---

## 9.2 Windows sobre Proxmox VE

1. Subir las ISOs: *Datacenter → local → ISO Images → Upload* (Windows y `virtio-win`).
2. *Create VM*:

| Pestaña | Configuración |
|---|---|
| OS | ISO de Windows · Guest OS: Microsoft Windows 11 |
| System | Machine `q35` · BIOS **OVMF (UEFI)** · EFI disk · **TPM v2.0** · Qemu Agent ✅ |
| Disks | Bus **VirtIO SCSI single** · 60 GB · Discard ✅ |
| CPU | 2 cores · Type `host` |
| Memory | 4096 MB |
| Network | Bridge `vmbr0` · Model **VirtIO (paravirtualized)** |

3. Agregar un segundo CD/DVD con la ISO `virtio-win`.
4. En el instalador de Windows: *Load driver* → `vioscsi\w11\amd64`.
5. Después de instalar: correr `virtio-win-guest-tools.exe` (drivers de red y balloon, y QEMU Guest Agent).

**Operación**
```bash
qm list                      # VMs del nodo
qm start 100 ; qm shutdown 100
qm snapshot 100 limpio       # snapshot antes de hacer cambios
qm config 100
```

---

## 📊 Comparación

| | KVM + virt-manager (Ubuntu) | Proxmox VE |
|---|---|---|
| Instalación | Paquetes sobre un SO de escritorio | SO dedicado (Debian + KVM) |
| Administración | Aplicación de escritorio / `virsh` | **Web (puerto 8006)** / `qm` |
| Snapshots y backups | Manuales | Integrados (vzdump, Proxmox Backup Server) |
| Contenedores | No | Sí (LXC) |
| Clúster y alta disponibilidad | No | Sí |
| Ideal para | Laboratorio en una estación de trabajo | Servidores y centros de datos |

Proxmox es el que más uso fuera de clase: en mi pasantía de TI en el **Metro de Santo Domingo (OPRET)** trabajo con virtualización en Proxmox.

## 🔒 Seguridad
- **Aislamiento:** una VM comprometida no debería afectar al host. Por eso se mantienen actualizados el hipervisor y el firmware.
- **Snapshots** antes de cambios o de analizar algo sospechoso: permiten volver a un estado limpio. Es la base de un laboratorio de análisis de malware.
- Panel de Proxmox: no exponerlo a Internet, usar **2FA** y usuarios con roles en vez de `root@pam`.
- La virtualización anidada es para laboratorio: **en producción baja el rendimiento**.

---

[⬅️ Volver al índice](../README.md)

# Lab 03 — Discos, particiones y recuperación de un arranque roto

## 🎯 Objetivo
Agregar discos a una VM, particionarlos, montarlos **de forma persistente**, **provocar un error de arranque** en `/etc/fstab`, recuperar el sistema y, al final, eliminar las particiones de forma limpia.

## 🖥️ Entorno
- Ubuntu Server en VMware Workstation.
- Dos discos virtuales nuevos de 5 GB (`/dev/sdb` y `/dev/sdc`), agregados con *VM → Settings → Add → Hard Disk*.

## 3.1 Crear dos particiones en los discos nuevos

```bash
lsblk                                   # identificar los discos nuevos
sudo fdisk /dev/sdb                     # n → p → 1 → Enter → Enter → w
sudo fdisk /dev/sdc                     # igual para el segundo disco

sudo mkfs.ext4 -L DATOS  /dev/sdb1
sudo mkfs.xfs  -L BACKUP /dev/sdc1      # dos sistemas de archivos distintos

sudo mkdir -p /mnt/datos /mnt/backup
sudo mount /dev/sdb1 /mnt/datos
sudo mount /dev/sdc1 /mnt/backup
df -hT | grep /mnt
```

## 3.2 Mantener las particiones al reiniciar

Monto por **UUID**, no por `/dev/sdX`, porque el nombre del dispositivo puede cambiar entre arranques si se agregan o quitan discos.

```bash
sudo blkid /dev/sdb1 /dev/sdc1
sudo cp /etc/fstab /etc/fstab.bak       # SIEMPRE respaldar antes de editar
sudo nano /etc/fstab
```
```fstab
# <dispositivo>                            <punto>      <tipo> <opciones>        <dump> <pass>
UUID=<uuid-de-sdb1>                         /mnt/datos   ext4   defaults          0      2
UUID=<uuid-de-sdc1>                         /mnt/backup  xfs    defaults,nofail   0      2
```
```bash
sudo mount -a          # probar fstab ANTES de reiniciar
sudo findmnt --verify  # valida la sintaxis de fstab
sudo reboot
df -hT | grep /mnt     # después del reinicio siguen montadas
```

## 3.3 Provocar el error y solucionarlo

**Provocar:** en fstab escribí un UUID inexistente (o un punto de montaje equivocado) en la línea de `/mnt/datos` y reinicié **sin** la opción `nofail`.

**Síntoma:** el sistema no termina de arrancar y cae en **emergency mode**:
```
You are in emergency mode. After logging in, type "journalctl -xb" to view system logs...
Give root password for maintenance (or press Control-D to continue):
```

**Solución:**
```bash
# 1. Entrar con la contraseña de root (o, si root está bloqueado, editar GRUB:
#    tecla 'e' → agregar  systemd.unit=emergency.target  o  init=/bin/bash)
journalctl -xb | grep -i -E "mount|fstab|dependency"   # ver qué unidad falló

# 2. Remontar la raíz en lectura-escritura si hace falta
mount -o remount,rw /

# 3. Corregir la línea (o restaurar el respaldo)
nano /etc/fstab            # arreglar UUID / ruta / tipo
#   ó
cp /etc/fstab.bak /etc/fstab

# 4. Validar y reiniciar
findmnt --verify
mount -a
systemctl daemon-reload
reboot
```

## 3.4 Eliminar las particiones correctamente

El orden importa: si se borra la partición antes de quitarla de fstab, el siguiente arranque vuelve a fallar.

```bash
sudo umount /mnt/datos /mnt/backup        # 1. desmontar
sudo nano /etc/fstab                      # 2. quitar las dos líneas
sudo findmnt --verify
sudo wipefs -a /dev/sdb1 /dev/sdc1        # 3. borrar firmas del sistema de archivos
sudo fdisk /dev/sdb                       # 4. d → w   (igual en /dev/sdc)
sudo partprobe
lsblk                                     # 5. verificar
sudo reboot                               # 6. confirmar que arranca limpio
```

## 🤖 Script
[`scripts/verificar-fstab.sh`](./scripts/verificar-fstab.sh) revisa que cada línea de fstab apunte a un dispositivo que existe, **antes** de reiniciar.

## 🧠 Lo que aprendí
- `fstab` es uno de los archivos más delicados del sistema: un error de una letra deja el servidor sin arrancar.
- Buenas prácticas: **respaldar**, montar por **UUID**, probar con `mount -a` y `findmnt --verify`, y usar `nofail` en discos que no son críticos.
- Saber entrar en emergency mode y editar GRUB también es una habilidad de **respuesta a incidentes**. Y también muestra por qué hay que **proteger GRUB con contraseña**: quien tenga acceso físico o a la consola puede tomar control del sistema.

---

[⬅️ Volver al índice](../README.md)

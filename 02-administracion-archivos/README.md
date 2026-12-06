# Lab 02 — Administración de archivos desde la terminal

## 🎯 Objetivo
Manejar el sistema de archivos solo con la CLI: crear, copiar, renombrar, editar, buscar y eliminar archivos y carpetas, usando los editores **Vim** y **Nano** y las herramientas de búsqueda **find** y **grep**.

## 🧪 Pasos

| # | Tarea | Comando |
|---|---|---|
| 2.1 | Crear una carpeta | `mkdir -p ~/lab02/documentos` |
| 2.2 | Crear un archivo | `touch ~/lab02/datos.txt` |
| 2.3 | Copiar el archivo a la carpeta | `cp ~/lab02/datos.txt ~/lab02/documentos/` |
| 2.4 | Renombrar el archivo | `mv ~/lab02/documentos/datos.txt ~/lab02/documentos/estudiante.txt` |
| 2.5 | Escribir la matrícula con **Vim** | `vim ~/lab02/documentos/estudiante.txt` |
| 2.6 | Escribir nombre y apellido con **Nano** | `nano ~/lab02/documentos/estudiante.txt` |
| 2.7 | Buscar archivos con "ssh" en el nombre dentro de `/etc` | `sudo find /etc -iname "*ssh*"` |
| 2.8 | Buscar "ssh" dentro del contenido de `/etc` | `sudo grep -ril "ssh" /etc` |
| 2.9 | Eliminar el archivo | `rm ~/lab02/documentos/estudiante.txt` |
| 2.10 | Eliminar la carpeta | `rm -r ~/lab02` |

### Vim en lo básico
```
i        → modo inserción (escribir)
Esc      → volver a modo normal
:w       → guardar        :q → salir
:wq      → guardar y salir
:q!      → salir sin guardar
```

### Nano en lo básico
```
Ctrl + O → guardar      Ctrl + X → salir
Ctrl + W → buscar       Ctrl + K → cortar línea
```

## 🔍 find vs grep

| | `find` | `grep` |
|---|---|---|
| Busca en | **nombres** y atributos de archivos | **contenido** de los archivos |
| Ejemplo | `find /etc -iname "*ssh*" -type f` | `grep -ril "PermitRootLogin" /etc/ssh` |
| Opciones útiles | `-type f/d`, `-mtime -1`, `-size +10M`, `-perm -4000` | `-r` recursivo, `-i` sin distinguir mayúsculas, `-l` solo nombres, `-n` número de línea |

Combinados:
```bash
# Archivos de configuración de SSH que tienen "Port" en su contenido
sudo find /etc -iname "*ssh*" -type f -exec grep -l "Port" {} \;
```

## 🤖 Script
[`scripts/lab02.sh`](./scripts/lab02.sh) ejecuta todo el laboratorio de forma automática y muestra cada paso. Útil para practicar o comprobarlo en otra máquina:
```bash
bash scripts/lab02.sh "Nombre Apellido" "MATRICULA"
```

## 🔒 Seguridad (lo que estas herramientas aportan en ciberseguridad)
```bash
# Binarios con SUID (posible escalada de privilegios)
find / -perm -4000 -type f 2>/dev/null

# Archivos modificados en las últimas 24 h dentro de /etc (respuesta a incidentes)
sudo find /etc -mtime -1 -type f

# ¿SSH permite login de root?
sudo grep -n "^PermitRootLogin" /etc/ssh/sshd_config
```
- `rm` **no tiene papelera**: un `rm -rf` mal escrito no se puede deshacer. Por eso uso `rm -ri` cuando no estoy seguro.

---

[⬅️ Volver al índice](../README.md)

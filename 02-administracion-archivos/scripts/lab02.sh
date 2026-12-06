#!/usr/bin/env bash
# =============================================================================
# Lab 02 - Administración de archivos desde la terminal
# Autor: Victor Manuel Pérez Féliz
# Uso:   bash lab02.sh "Nombre Apellido" "MATRICULA"
# Descripción: ejecuta los pasos 2.1 a 2.10 del laboratorio mostrando cada
#              comando y su resultado. Los pasos de Vim y Nano se hacen de
#              forma no interactiva para poder automatizarlos.
# =============================================================================
set -euo pipefail

NOMBRE="${1:-Nombre Apellido}"
MATRICULA="${2:-00000000}"
BASE="${HOME}/lab02"
CARPETA="${BASE}/documentos"

# Imprime un título por cada paso
paso() { printf '\n\e[1;34m==> %s\e[0m\n' "$1"; }

paso "2.1 Crear una carpeta"
mkdir -p "${CARPETA}"
ls -ld "${CARPETA}"

paso "2.2 Crear un archivo"
touch "${BASE}/datos.txt"
ls -l "${BASE}/datos.txt"

paso "2.3 Copiar el archivo dentro de la carpeta"
cp "${BASE}/datos.txt" "${CARPETA}/"
ls -l "${CARPETA}"

paso "2.4 Renombrar el archivo"
mv "${CARPETA}/datos.txt" "${CARPETA}/estudiante.txt"
ls -l "${CARPETA}"

paso "2.5 Escribir la matrícula con Vim (modo Ex, no interactivo)"
if command -v vim >/dev/null 2>&1; then
  vim -Es "${CARPETA}/estudiante.txt" <<EOF
normal! iMatrícula: ${MATRICULA}
wq
EOF
else
  echo "Vim no está instalado, se escribe con echo"; echo "Matrícula: ${MATRICULA}" >> "${CARPETA}/estudiante.txt"
fi

paso "2.6 Escribir nombre y apellido (equivalente a editar con Nano)"
# Nano no tiene modo por lotes: se agrega la línea con printf
printf 'Nombre: %s\n' "${NOMBRE}" >> "${CARPETA}/estudiante.txt"
cat "${CARPETA}/estudiante.txt"

paso "2.7 Buscar archivos con 'ssh' en el nombre dentro de /etc (find)"
find /etc -iname "*ssh*" 2>/dev/null | head -n 15 || true

paso "2.8 Buscar 'ssh' dentro del contenido de /etc (grep)"
grep -ril "ssh" /etc 2>/dev/null | head -n 15 || true

paso "2.9 Eliminar el archivo"
rm -v "${CARPETA}/estudiante.txt" "${BASE}/datos.txt"

paso "2.10 Eliminar la carpeta"
rm -rv "${BASE}"

printf '\n\e[1;32mLaboratorio completado.\e[0m\n'

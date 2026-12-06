#!/usr/bin/env bash
# =============================================================================
# verificar-fstab.sh - Revisa /etc/fstab antes de reiniciar
# Autor: Victor Manuel Pérez Féliz
# Uso:   sudo bash verificar-fstab.sh [ruta_fstab]
# Descripción: comprueba que cada UUID, LABEL o dispositivo de fstab exista y
#              que el punto de montaje sea un directorio. Evita caer en
#              "emergency mode" por un error de escritura.
# =============================================================================
set -uo pipefail

FSTAB="${1:-/etc/fstab}"
errores=0

[[ -r "${FSTAB}" ]] || { echo "No se puede leer ${FSTAB}"; exit 1; }

while read -r dispositivo punto tipo opciones _; do
  # Saltar comentarios y líneas vacías
  [[ -z "${dispositivo}" || "${dispositivo}" =~ ^# ]] && continue
  # Swap y sistemas virtuales no tienen punto de montaje real
  [[ "${tipo}" == "swap" || "${punto}" == "none" ]] && continue

  case "${dispositivo}" in
    UUID=*)  ruta="/dev/disk/by-uuid/${dispositivo#UUID=}" ;;
    LABEL=*) ruta="/dev/disk/by-label/${dispositivo#LABEL=}" ;;
    /dev/*)  ruta="${dispositivo}" ;;
    *)       ruta="" ;;   # tmpfs, nfs, etc.
  esac

  if [[ -n "${ruta}" && ! -e "${ruta}" ]]; then
    if [[ "${opciones}" == *nofail* ]]; then
      echo "AVISO  ${dispositivo} no existe (tiene nofail, el arranque continuará)"
    else
      echo "ERROR  ${dispositivo} no existe -> el sistema caería en emergency mode"
      ((errores++))
    fi
  fi

  if [[ ! -d "${punto}" ]]; then
    echo "ERROR  el punto de montaje ${punto} no existe"
    ((errores++))
  fi
done < "${FSTAB}"

if command -v findmnt >/dev/null 2>&1; then
  findmnt --verify --tab-file "${FSTAB}" >/dev/null 2>&1 || {
    echo "ERROR  findmnt --verify encontró problemas de sintaxis"; ((errores++)); }
fi

if (( errores == 0 )); then
  echo "OK     ${FSTAB} parece correcto. Es seguro reiniciar."
else
  echo "Se encontraron ${errores} error(es). Corrígelos antes de reiniciar."
  exit 2
fi

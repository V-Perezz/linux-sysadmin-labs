#!/usr/bin/env bash
# =============================================================================
# generar-certificado.sh - Crea un certificado autofirmado para el laboratorio
# Autor: Victor Manuel Pérez Féliz
# Uso:   sudo bash generar-certificado.sh [dominio] [carpeta_destino]
# =============================================================================
set -euo pipefail

DOMINIO="${1:-web.lab.local}"
DESTINO="${2:-/etc/ssl/lab}"

mkdir -p "${DESTINO}"

openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout "${DESTINO}/lab.key" \
  -out    "${DESTINO}/lab.crt" \
  -subj   "/C=DO/ST=Barahona/O=Lab/CN=${DOMINIO}" \
  -addext "subjectAltName=DNS:${DOMINIO},DNS:localhost,IP:127.0.0.1"

# La llave privada solo debe poder leerla su dueño
chmod 600 "${DESTINO}/lab.key"
chmod 644 "${DESTINO}/lab.crt"

echo "Certificado creado en ${DESTINO}:"
openssl x509 -in "${DESTINO}/lab.crt" -noout -subject -dates -ext subjectAltName

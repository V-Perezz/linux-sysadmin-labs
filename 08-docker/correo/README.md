# Servidor de correo en Docker (docker-mailserver)

Es la versión en contenedor del [Lab 06](../../06-servidor-correo/): el mismo Postfix + Dovecot, pero empaquetado y desplegado en minutos.

> ⚠️ Los puertos 25, 587 y 993 no pueden estar ocupados por un Postfix instalado en el host. Si el Lab 06 corre en la misma VM, primero hay que detenerlo: `sudo systemctl stop postfix dovecot`.

```bash
docker compose up -d

# Crear las dos cuentas (pide la contraseña de forma interactiva)
docker exec -it mailserver setup email add usuario1@lab.local
docker exec -it mailserver setup email add usuario2@lab.local
docker exec -it mailserver setup email list

# Ver logs
docker logs -f mailserver
```

**Prueba:** configurar las dos cuentas en Thunderbird (IMAP `993` SSL/TLS, SMTP `587` STARTTLS, aceptando el certificado autofirmado) y enviar un correo de una a la otra.

La carpeta `dms/` se crea al arrancar y guarda los buzones, la configuración y los logs. **No se sube al repositorio**, porque contiene las cuentas y sus hashes de contraseña.

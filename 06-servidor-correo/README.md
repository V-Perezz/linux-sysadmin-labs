# Lab 06 — Servidor de correo electrónico local

## 🎯 Objetivo
Montar un servidor de correo para el dominio `lab.local` con **dos usuarios** que se envían mensajes entre sí: **Postfix** para enviar (SMTP) y **Dovecot** para leer (IMAP).

## 🧩 Arquitectura

```
 usuario1 ──SMTP (25/587)──► Postfix (MTA) ──► /home/<usuario>/Maildir ◄── Dovecot (IMAP 143/993) ◄── usuario2
                                                                                   ▲
                                                               Thunderbird / mail / telnet
```

| Componente | Función |
|---|---|
| **Postfix** | MTA: recibe y entrega el correo (SMTP) |
| **Dovecot** | MDA/IMAP: permite a los clientes leer el buzón |
| **Maildir** | Formato de buzón: un archivo por mensaje |

## ⚙️ Instalación

```bash
sudo hostnamectl set-hostname mail.lab.local
echo "127.0.1.1 mail.lab.local mail" | sudo tee -a /etc/hosts

sudo apt install -y postfix dovecot-imapd mailutils
#  Asistente de Postfix: "Internet Site" → nombre de correo: lab.local
```

### Postfix (`/etc/postfix/main.cf`, líneas clave)
```bash
sudo postconf -e "myhostname = mail.lab.local"
sudo postconf -e "mydomain = lab.local"
sudo postconf -e 'myorigin = $mydomain'
sudo postconf -e 'mydestination = $myhostname, $mydomain, localhost'
sudo postconf -e "mynetworks = 127.0.0.0/8 192.168.56.0/24"
sudo postconf -e "home_mailbox = Maildir/"
sudo postconf -e "inet_interfaces = all"
sudo postconf -e "smtpd_banner = \$myhostname ESMTP"     # no revelar versión
sudo systemctl restart postfix
```

### Dovecot
```bash
# /etc/dovecot/conf.d/10-mail.conf
mail_location = maildir:~/Maildir
# /etc/dovecot/conf.d/10-auth.conf
disable_plaintext_auth = yes     # solo autenticación sobre TLS
auth_mechanisms = plain login
```
```bash
sudo systemctl restart dovecot
```

### Los dos usuarios
```bash
sudo adduser usuario1
sudo adduser usuario2
```

### Firewall
```bash
sudo ufw allow 25,587,993/tcp
```

## ✅ Pruebas

**1. Enviar desde la terminal**
```bash
echo "Hola desde usuario1" | mail -s "Prueba lab 06" usuario2@lab.local
```

**2. Conversación SMTP a mano (para entender el protocolo)**
```
$ telnet localhost 25
220 mail.lab.local ESMTP
HELO lab.local
MAIL FROM:<usuario2@lab.local>
RCPT TO:<usuario1@lab.local>
DATA
Subject: Respuesta

Recibido, saludos.
.
250 2.0.0 Ok: queued
QUIT
```

**3. Verificar la entrega**
```bash
sudo ls /home/usuario2/Maildir/new/        # un archivo por mensaje
sudo tail -f /var/log/mail.log             # status=sent (delivered to maildir)
mailq                                      # cola vacía = todo entregado
```

**4. Cliente gráfico:** Thunderbird con IMAP `mail.lab.local:993` (SSL/TLS) y SMTP `:587` (STARTTLS), con cada usuario.

## 🔒 Seguridad
- **No es un relay abierto**: `mynetworks` limitado a la red del laboratorio. Un relay abierto termina en listas negras por enviar spam.
- Contraseñas IMAP **solo sobre TLS** (`disable_plaintext_auth = yes`).
- Banner SMTP sin la versión del software.
- Para salir a Internet harían falta registros DNS **MX, SPF, DKIM y DMARC**, que son los que evitan la suplantación del dominio (phishing).

## 🧠 Lo que aprendí
Al hacer la sesión SMTP a mano entendí por qué es tan fácil **falsificar el remitente** (`MAIL FROM` acepta lo que sea). Es la base de muchos ataques de phishing, y por eso existen SPF, DKIM y DMARC.

---

[⬅️ Volver al índice](../README.md)

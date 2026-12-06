# Lab 04 — Servidores web con HTTPS (Apache, Nginx y Python)

## 🎯 Objetivo
Levantar el mismo sitio con **tres servidores web distintos**, todos con **HTTPS** usando un certificado local, y comparar cómo se configura TLS en cada uno.

| # | Servidor | Puerto HTTPS | Configuración |
|---|---|---|---|
| 4.1 | Apache 2 | 443 | [`apache/lab.conf`](./apache/lab.conf) |
| 4.2 | Nginx | 8443 | [`nginx/lab.conf`](./nginx/lab.conf) |
| 4.3 | Python (`http.server` + `ssl`) | 4443 | [`python/https_server.py`](./python/https_server.py) |

> En el laboratorio cada uno corrió en su propia VM o en su propio turno. Aquí les asigno puertos distintos para que puedan coexistir.

## 🔐 1. Certificado local

```bash
sudo mkdir -p /etc/ssl/lab
sudo openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /etc/ssl/lab/lab.key -out /etc/ssl/lab/lab.crt \
  -subj "/C=DO/ST=Barahona/O=Lab/CN=web.lab.local" \
  -addext "subjectAltName=DNS:web.lab.local,DNS:localhost,IP:127.0.0.1"
sudo chmod 600 /etc/ssl/lab/lab.key
```
O con el script [`scripts/generar-certificado.sh`](./scripts/generar-certificado.sh).

> Es **autofirmado**, así que el navegador muestra una advertencia. En producción usaría **Let's Encrypt** (`certbot`) o, para una red interna, una **CA propia** (con `mkcert` o una CA en OpenSSL) instalada como confiable en los clientes.

## 4.1 Apache
```bash
sudo apt install -y apache2
sudo a2enmod ssl headers
sudo cp apache/lab.conf /etc/apache2/sites-available/lab.conf
sudo a2ensite lab && sudo a2dissite 000-default
sudo apache2ctl configtest && sudo systemctl reload apache2
```

## 4.2 Nginx
```bash
sudo apt install -y nginx
sudo cp nginx/lab.conf /etc/nginx/sites-available/lab.conf
sudo ln -s /etc/nginx/sites-available/lab.conf /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

## 4.3 Python
```bash
python3 python/https_server.py --cert /etc/ssl/lab/lab.crt --key /etc/ssl/lab/lab.key --port 4443
```

## 🔥 Firewall
```bash
sudo ufw allow 80,443,8443,4443/tcp
```

## ✅ Verificación
```bash
curl -kI https://localhost          # Apache
curl -kI https://localhost:8443     # Nginx
curl -kI https://localhost:4443     # Python
# Ver el certificado y la versión de TLS negociada
openssl s_client -connect localhost:443 -servername web.lab.local </dev/null | grep -E "subject=|Protocol|Cipher"
# Comprobar la redirección HTTP → HTTPS
curl -I http://localhost
```

## 📊 Comparación

| | Apache | Nginx | Python |
|---|---|---|---|
| Arquitectura | Procesos/hilos (MPM) | Asíncrona por eventos | Un proceso, para pruebas |
| Uso típico | Hosting, `.htaccess`, PHP | Proxy inverso, alto tráfico, estáticos | Pruebas rápidas y desarrollo |
| Activar TLS | `mod_ssl` + `SSLEngine on` | `listen 443 ssl` | `ssl.SSLContext.wrap_socket()` |
| Producción | ✅ | ✅ | ❌ |

## 🔒 Hardening aplicado
- Solo **TLS 1.2 y 1.3**: SSLv3, TLS 1.0 y TLS 1.1 desactivados.
- **Redirección 301** de HTTP a HTTPS.
- Cabeceras de seguridad: `Strict-Transport-Security`, `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`.
- Ocultar la versión del servidor (`ServerTokens Prod`, `server_tokens off`).
- Llave privada con permisos `600`, solo legible por root.

Lo uso en mis proyectos reales: mis aplicaciones en producción corren detrás de **Nginx + PM2** en VPS, con TLS gestionado a través de **Cloudflare**.

---

[⬅️ Volver al índice](../README.md)

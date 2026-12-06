# Lab 08 — Contenedores con Docker

## 🎯 Objetivo
Instalar **Docker Engine** en Ubuntu Server y desplegar cuatro servicios en contenedores: un **juego**, un **sistema de inventario**, una **página web** y un **servidor de correo**, todos definidos como código con **Docker Compose**.

| # | Servicio | Imagen | Puerto | Archivo |
|---|---|---|---|---|
| 1 | Docker Engine + Compose | repositorio oficial de Docker | — | — |
| 2 | Juego 2048 | `alexwhen/docker-2048` | 8081 | [`juego/compose.yml`](./juego/compose.yml) |
| 3 | Inventario (Homebox) | `ghcr.io/sysadminsmedia/homebox` | 7745 | [`inventario/compose.yml`](./inventario/compose.yml) |
| 4 | Página web | `nginx:alpine` | 8082 | [`web/compose.yml`](./web/compose.yml) |
| 5 | Servidor de correo | `docker-mailserver` | 25 / 587 / 993 | [`correo/compose.yml`](./correo/compose.yml) |

## 1. Instalar Docker en Ubuntu Server
```bash
# Quitar paquetes viejos o no oficiales
for p in docker.io docker-compose podman-docker containerd runc; do sudo apt remove -y $p; done

# Repositorio oficial
sudo apt update && sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" \
| sudo tee /etc/apt/sources.list.d/docker.list
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

sudo systemctl enable --now docker
sudo docker run --rm hello-world
docker compose version
```

## 2–5. Desplegar los servicios
Cada servicio vive en su carpeta con su `compose.yml`:
```bash
cd juego      && docker compose up -d && cd ..
cd inventario && docker compose up -d && cd ..
cd web        && docker compose up -d && cd ..
cd correo     && docker compose up -d && cd ..
```

| Servicio | Acceso |
|---|---|
| Juego | `http://IP:8081` |
| Inventario | `http://IP:7745`: crear cuenta y registrar artículos |
| Web | `http://IP:8082` |
| Correo | ver [`correo/README.md`](./correo/README.md) para crear las cuentas |

## ✅ Verificación
```bash
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
docker compose -f inventario/compose.yml logs -f
docker stats --no-stream            # consumo de CPU y RAM por contenedor
docker volume ls                    # datos persistentes
```

## 🧠 Conceptos

| Concepto | En este lab |
|---|---|
| **Imagen** | La plantilla de solo lectura (`nginx:alpine`) |
| **Contenedor** | La instancia que corre a partir de la imagen |
| **Volumen** | Los datos que sobreviven al contenedor (inventario, buzones de correo) |
| **Bind mount** | Carpeta del host montada en el contenedor (`./html` de la web) |
| **Red** | Compose crea una red aislada por proyecto |
| **Contenedor vs VM** | El contenedor comparte el kernel del host: es más liviano y arranca en segundos, pero aísla menos que una VM |

## 🔒 Seguridad en Docker
- Pertenecer al grupo `docker` **equivale a ser root** en el host. Por eso solo se agregan usuarios de confianza.
- Docker **se salta UFW**: los puertos publicados con `ports:` quedan expuestos aunque el firewall diga lo contrario. Para servicios internos publico en `127.0.0.1:PUERTO`.
- Usar imágenes **oficiales o verificadas** y fijar versiones en producción (no `latest`).
- `restart: unless-stopped`, límites de memoria y `read_only` / `no-new-privileges` donde el servicio lo permite.
- Escanear imágenes por vulnerabilidades: `docker scout cves nginx:alpine` o `trivy image nginx:alpine`.

---

[⬅️ Volver al índice](../README.md)

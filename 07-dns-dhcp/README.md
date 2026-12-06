# Lab 07 — Servicios de red: DNS (BIND9) y DHCP

## 🎯 Objetivo
Que la red del laboratorio sea **autosuficiente**: un servidor **DHCP** entrega IP, gateway y DNS a los clientes, y un servidor **DNS** propio resuelve los nombres del dominio `lab.local`.

## 🗺️ Diseño

| Parámetro | Valor |
|---|---|
| Red | 192.168.56.0/24 |
| Servidor DNS/DHCP (`ns1.lab.local`) | 192.168.56.10 (IP estática) |
| Gateway | 192.168.56.1 |
| Rango DHCP | 192.168.56.100 – 192.168.56.200 |
| Dominio | `lab.local` |

### IP estática del servidor (Netplan)
```yaml
# /etc/netplan/01-lab.yaml
network:
  version: 2
  ethernets:
    ens37:
      addresses: [192.168.56.10/24]
      routes:
        - to: default
          via: 192.168.56.1
      nameservers:
        addresses: [127.0.0.1]
        search: [lab.local]
```
```bash
sudo netplan apply
```

---

## 7.1 Servidor DNS con BIND9

```bash
sudo apt install -y bind9 bind9utils dnsutils
sudo cp config/named.conf.options /etc/bind/
sudo cp config/named.conf.local   /etc/bind/
sudo cp config/db.lab.local       /etc/bind/
sudo cp config/db.192.168.56      /etc/bind/

# Validar antes de reiniciar
sudo named-checkconf
sudo named-checkzone lab.local /etc/bind/db.lab.local
sudo named-checkzone 56.168.192.in-addr.arpa /etc/bind/db.192.168.56
sudo systemctl restart named
sudo ufw allow 53
```
Archivos: [`named.conf.options`](./config/named.conf.options) · [`named.conf.local`](./config/named.conf.local) · [zona directa](./config/db.lab.local) · [zona inversa](./config/db.192.168.56)

**Pruebas**
```bash
dig @192.168.56.10 web.lab.local +short        # → 192.168.56.11
dig @192.168.56.10 -x 192.168.56.11 +short     # → web.lab.local.  (resolución inversa)
dig @192.168.56.10 lab.local MX +short         # → 10 mail.lab.local.
nslookup www.lab.local 192.168.56.10           # CNAME → web
dig @192.168.56.10 google.com +short           # reenvío a DNS públicos
```

---

## 7.2 Servidor DHCP

```bash
sudo apt install -y isc-dhcp-server
sudo cp config/dhcpd.conf /etc/dhcp/dhcpd.conf
# Interfaz por la que se atiende
sudo sed -i 's/^INTERFACESv4=.*/INTERFACESv4="ens37"/' /etc/default/isc-dhcp-server
sudo dhcpd -t -cf /etc/dhcp/dhcpd.conf        # validar sintaxis
sudo systemctl restart isc-dhcp-server
sudo ufw allow 67/udp
```
Archivo: [`dhcpd.conf`](./config/dhcpd.conf)

> Nota: ISC DHCP ya no tiene mantenimiento y su sucesor es **ISC Kea**. Lo usé porque es el estándar en los cursos y su configuración es más simple de entender.

**Pruebas desde un cliente**
```bash
# Linux
sudo dhclient -r && sudo dhclient -v       # liberar y renovar (o: nmcli con up <conexión>)
ip a ; resolvectl status
```
```bat
:: Windows
ipconfig /release
ipconfig /renew
ipconfig /all          :: IP del rango, DNS 192.168.56.10, sufijo lab.local
```
En el servidor:
```bash
cat /var/lib/dhcp/dhcpd.leases              # concesiones entregadas
journalctl -u isc-dhcp-server | grep -E "DHCPDISCOVER|DHCPOFFER|DHCPREQUEST|DHCPACK"
```

## 🔄 Proceso DORA
```
Cliente ──DHCPDISCOVER (broadcast)──► Servidor
Cliente ◄──────DHCPOFFER─────────────  Servidor
Cliente ──DHCPREQUEST────────────────► Servidor
Cliente ◄──────DHCPACK───────────────  Servidor
```

## 🔒 Seguridad
- **DNS:** recursión solo para la red interna (`allow-recursion`), **transferencias de zona prohibidas** (`allow-transfer { none; }`) y versión oculta. Una transferencia de zona abierta (AXFR) le regala al atacante el mapa completo de la red.
- **DHCP:** `authoritative;` en el servidor legítimo. En los switches, **DHCP Snooping** evita servidores DHCP falsos (*rogue DHCP*), que se usan para ataques Man-in-the-Middle.
- **DNS spoofing:** a largo plazo, DNSSEC.

---

[⬅️ Volver al índice](../README.md)

#!/usr/bin/env python3
"""
Servidor web HTTPS mínimo con la librería estándar de Python.
Autor: Victor Manuel Pérez Féliz

Uso:
    python3 https_server.py --cert lab.crt --key lab.key --port 4443 --dir /var/www/lab

Solo para laboratorio y pruebas: http.server no está pensado para producción.
"""
import argparse
import functools
import http.server
import ssl


class ManejadorSeguro(http.server.SimpleHTTPRequestHandler):
    """Agrega cabeceras de seguridad y oculta la versión del servidor."""

    server_version = "LabServer"
    sys_version = ""

    def end_headers(self):
        self.send_header("Strict-Transport-Security", "max-age=31536000")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("X-Frame-Options", "DENY")
        super().end_headers()


def main():
    parser = argparse.ArgumentParser(description="Servidor HTTPS de laboratorio")
    parser.add_argument("--cert", required=True, help="Ruta del certificado (.crt)")
    parser.add_argument("--key", required=True, help="Ruta de la llave privada (.key)")
    parser.add_argument("--port", type=int, default=4443, help="Puerto HTTPS")
    parser.add_argument("--dir", default=".", help="Carpeta que se va a servir")
    args = parser.parse_args()

    # Contexto TLS: solo TLS 1.2 o superior
    contexto = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    contexto.minimum_version = ssl.TLSVersion.TLSv1_2
    contexto.load_cert_chain(certfile=args.cert, keyfile=args.key)

    manejador = functools.partial(ManejadorSeguro, directory=args.dir)
    servidor = http.server.ThreadingHTTPServer(("0.0.0.0", args.port), manejador)
    servidor.socket = contexto.wrap_socket(servidor.socket, server_side=True)

    print(f"Sirviendo {args.dir} en https://0.0.0.0:{args.port} (Ctrl+C para detener)")
    try:
        servidor.serve_forever()
    except KeyboardInterrupt:
        print("\nServidor detenido.")
    finally:
        servidor.server_close()


if __name__ == "__main__":
    main()

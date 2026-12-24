#!/usr/bin/env python3
"""
Local HTTP server for the DNS Resolution Redirection educational demo.
Binds strictly to 127.0.0.1. Prefers port 80 and falls back to port 8000.
Does not modify any system, DNS, or hosts configuration.
"""

from __future__ import annotations

import argparse
import functools
import http.server
import socketserver
import sys
from pathlib import Path

HOST = "127.0.0.1"
PREFERRED_PORTS = (80, 8000)


class DemoHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
    """Serves static files from the web/ directory with no-cache headers."""

    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate")
        self.send_header("Pragma", "no-cache")
        self.send_header("Expires", "0")
        super().end_headers()


class ReusableTCPServer(socketserver.TCPServer):
    allow_reuse_address = True


def start_server(web_dir: Path, requested_port: int | None = None) -> None:
    if not web_dir.is_dir():
        print(f"[ERROR] Khong tim thay thu muc web: {web_dir}", file=sys.stderr)
        sys.exit(1)

    handler = functools.partial(DemoHTTPRequestHandler, directory=str(web_dir))
    ports_to_try = (requested_port,) if requested_port else PREFERRED_PORTS

    httpd = None
    active_port = None

    for port in ports_to_try:
        try:
            httpd = ReusableTCPServer((HOST, port), handler)
            active_port = port
            break
        except PermissionError:
            print(f"[WARN] Port {port} khong kha dung (thieu quyen hoac bi chan).")
        except OSError as exc:
            print(f"[WARN] Port {port} khong kha dung ({exc.strerror or exc}).")

    if httpd is None or active_port is None:
        print(
            "[ERROR] Khong the khoi dong may chu tren port 80 hoac 8000. "
            "Hay kiem tra xem co ung dung nao dang chiem port khong.",
            file=sys.stderr,
        )
        sys.exit(1)

    url = f"http://{HOST}" if active_port == 80 else f"http://{HOST}:{active_port}"
    print("=" * 60)
    print("  DNS HIJACKING SIMULATION - Local Educational HTTP Server")
    print("=" * 60)
    print(f"  Trang thai : DANG CHAY (ACTIVE)")
    print(f"  Dia chi    : {url}")
    print(f"  Thu muc    : {web_dir}")
    print(f"  Dung server: Nhan Ctrl + C")
    print("=" * 60, flush=True)

    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n[INFO] Dang dung may chu cuc bo...")
    finally:
        httpd.server_close()
        print("[INFO] May chu da dung an toan.")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Khoi dong Python HTTP Server cuc bo cho bai thuc hanh DNS Resolution Redirection."
    )
    parser.add_argument(
        "--port",
        type=int,
        default=None,
        help="Chi dinh port cu the (mac dinh uu tien 80, du phong 8000).",
    )
    args = parser.parse_args()

    project_root = Path(__file__).resolve().parent.parent
    web_dir = project_root / "web"
    start_server(web_dir=web_dir, requested_port=args.port)


if __name__ == "__main__":
    main()

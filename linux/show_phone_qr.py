#!/usr/bin/env python3
"""Inicia o servidor do Celular do Jason (se nao estiver rodando) e mostra o QR Code na tela."""
import os
import socket
import subprocess
import time
from pathlib import Path

BASE = Path.home() / ".local/share/BunkerBRLauncher")
SERVER = BASE / "companion_phone.py"
QR = BASE / "companion-qr.png"
PORT = 8087


def port_open():
    try:
        with socket.create_connection(("127.0.0.1", PORT), timeout=0.5):
            return True
    except Exception:
        return False


def get_ip():
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("1.1.1.1", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "127.0.0.1"


if not port_open():
    subprocess.Popen(
        ["/usr/bin/python3", str(SERVER)],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    )
    for _ in range(20):
        if port_open() and QR.exists():
            break
        time.sleep(0.15)

url = f"http://{get_ip()}:{PORT}"
subprocess.run(["qrencode", "-o", str(QR), "-s", "10", "-m", "2", url], check=False)

# Open clean GTK3 popup with QR Code + URL
import ctypes
gtk = ctypes.CDLL("libgtk-3.so.0")
gobj = ctypes.CDLL("libgobject-2.0.so.0")
gdkp = ctypes.CDLL("libgdk_pixbuf-2.0.so.0")

gtk.gtk_init(None, None)
gtk.gtk_window_new.restype = ctypes.c_void_p
gtk.gtk_window_set_title.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
gtk.gtk_window_set_default_size.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int]
gtk.gtk_window_set_position.argtypes = [ctypes.c_void_p, ctypes.c_int]
gtk.gtk_box_new.argtypes = [ctypes.c_int, ctypes.c_int]
gtk.gtk_box_new.restype = ctypes.c_void_p
gtk.gtk_container_set_border_width.argtypes = [ctypes.c_void_p, ctypes.c_uint]
gtk.gtk_container_add.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
gtk.gtk_box_pack_start.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_uint]
gtk.gtk_label_new.argtypes = [ctypes.c_char_p]
gtk.gtk_label_new.restype = ctypes.c_void_p
gtk.gtk_label_set_markup.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
gtk.gtk_image_new_from_file.argtypes = [ctypes.c_char_p]
gtk.gtk_image_new_from_file.restype = ctypes.c_void_p
gtk.gtk_widget_show_all.argtypes = [ctypes.c_void_p]
CB = ctypes.CFUNCTYPE(None, ctypes.c_void_p, ctypes.c_void_p)
gobj.g_signal_connect_data.argtypes = [ctypes.c_void_p, ctypes.c_char_p, CB, ctypes.c_void_p, ctypes.c_void_p, ctypes.c_int]
quit_cb = CB(lambda w, d: gtk.gtk_main_quit())

win = gtk.gtk_window_new(0)
gtk.gtk_window_set_title(win, b"Celular do Jason (QR Code) - Gamer Bunker BR")
gtk.gtk_window_set_default_size(win, 380, 460)
gtk.gtk_window_set_position(win, 1)
gobj.g_signal_connect_data(win, b"destroy", quit_cb, None, None, 0)

box = gtk.gtk_box_new(1, 12)
gtk.gtk_container_set_border_width(box, 20)
gtk.gtk_container_add(win, box)

t1 = gtk.gtk_label_new(None)
gtk.gtk_label_set_markup(t1, b"<span size='x-large' weight='bold'>CELULAR DO JASON (GTA VI)</span>")
gtk.gtk_box_pack_start(box, t1, 0, 0, 0)

t2 = gtk.gtk_label_new(None)
gtk.gtk_label_set_markup(t2, f"<span>Aponte a camera do seu celular (mesmo Wi-Fi):\n\n<b>{url}</b></span>".encode())
gtk.gtk_box_pack_start(box, t2, 0, 0, 0)

img = gtk.gtk_image_new_from_file(str(QR).encode())
gtk.gtk_box_pack_start(box, img, 1, 1, 4)

t3 = gtk.gtk_label_new(None)
gtk.gtk_label_set_markup(t3, b"<span size='small'>Servidor continua rodando em segundo plano mesmo se fechar esta janela.\nYouTube: @GAMER-BUNKER-BR</span>")
gtk.gtk_box_pack_start(box, t3, 0, 0, 0)

gtk.gtk_widget_show_all(win)
gtk.gtk_main()

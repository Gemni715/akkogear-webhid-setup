# Akko WebHID Setup

Setup automatizado do Akko WebHID (web.akkogear.com) no Linux (Arch/CachyOS).

- Detecta o navegador Chromium (Helium/Chrome/Brave)
- Aplica a regra udev (hidraw 0666) — permissao permanente
- Cria o lancador com --enable-experimental-webhid
- Abre o site

Uso: ./setup-akkogear.sh

#!/bin/bash
# Setup Akko WebHID — 1 comando faz tudo: regra udev + lançador + abre o site
set -e

# 1. Detecta o navegador Chromium-based (WebHID só existe nele; Firefox NÃO)
BROWSER=""
for b in helium-browser chromium chromium-browser google-chrome google-chrome-stable brave-browser vivaldi; do
  command -v "$b" >/dev/null 2>&1 && { BROWSER="$b"; break; }
done
if [ -z "$BROWSER" ]; then
  echo "Nenhum navegador Chromium encontrado. Instalando Helium..."
  pacman -S --noconfirm helium-browser-bin 2>/dev/null || paru -S --noconfirm helium-browser-bin
  command -v helium-browser >/dev/null 2>&1 || { echo "Helium não instalado!"; exit 1; }
  BROWSER="helium-browser"
fi
echo "Navegador: $BROWSER"

# 2. Regra udev: dá acesso ao usuário ao hidraw (interface de configuração)
RULE='SUBSYSTEM=="usb", ATTR{idVendor}=="3151", ATTR{idProduct}=="502d", MODE="0666"
KERNEL=="hidraw*", MODE="0666"
KERNEL=="event*", MODE="0666"'
RULE_FILE="/etc/udev/rules.d/99-akko.rules"
if [ "$(cat "$RULE_FILE" 2>/dev/null)" != "$RULE" ]; then
  printf '%s\n' "$RULE" | sudo tee "$RULE_FILE" >/dev/null || echo "$RULE" > "$RULE_FILE" || true
fi
sudo udevadm control --reload 2>/dev/null || true
# Cache da senha do sudo (1 só vez) e aplica sem reiniciar
sudo -v 2>/dev/null || true
for d in /sys/bus/usb/devices/*; do sudo udevadm trigger --action=add "$d" 2>/dev/null || true; done
echo "Permissões hidraw: $(ls -la /dev/hidraw* 2>/dev/null | head -1)"

# 3. Lançador: abre o site sempre com as flags WebHID
cat > "$HOME/akkogear-web.sh" <<EOF
#!/bin/bash
exec "$BROWSER" --enable-experimental-webhid --enable-features=WebHID https://web.akkogear.com/
EOF
chmod +x "$HOME/akkogear-web.sh"

# 4. Entrada no menu (se o navegador tem .desktop, aponta para o lançador)
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/akkogear-web.desktop" <<EOF
[Desktop Entry]
Name=Akko Web
Exec=$HOME/akkogear-web.sh
Type=Application
Categories=Utility;
Terminal=false
EOF

echo "OK — lançador: ~/akkogear-web.sh"
# 5. Abre o site
exec "$HOME/akkogear-web.sh"

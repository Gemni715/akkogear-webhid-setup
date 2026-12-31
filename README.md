# Akko WebHID Setup

Setup automatizado do Akko WebHID (web.akkogear.com) no Linux (Arch/CachyOS).

## Uso

```bash
./scripts/setup-akkogear.sh
```

## O que faz

- Detecta o navegador Chromium (Helium/Chrome/Brave)
- Aplica a regra udev (hidraw 0666) - permissao permanente
- Cria o lancador com --enable-experimental-webhid
- Abre o site

## Estrutura

- `scripts/` - setup e lancador
- `config/udev-rules.d/` - regra udev permanente

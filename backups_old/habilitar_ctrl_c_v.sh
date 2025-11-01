#!/bin/bash
# Este script pode ser executado antes de abrir um aplicativo
# para garantir que Ctrl+C/V funcione

# Configurar variáveis de ambiente que podem ajudar
export GDK_BACKEND=x11
export QT_X11_NO_MITSHM=1

# Garantir que clipboard está acessível
xclip -selection clipboard -o > /dev/null 2>&1 || true

echo "Clipboard configurado. Agora abra seu aplicativo."
echo "Teste Ctrl+C/V no aplicativo."

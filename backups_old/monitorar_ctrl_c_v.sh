#!/bin/bash
#
# Monitora Ctrl+C/V em tempo real
#

echo "📊 Monitorando Ctrl+C/V"
echo "======================="
echo ""
echo "Este script vai monitorar o log do xbindkeys em tempo real."
echo "Pressione Ctrl+C neste terminal para parar o monitoramento."
echo ""
echo "Agora, em OUTRO aplicativo (Mousepad, etc):"
echo "  1. Selecione um texto"
echo "  2. Pressione Ctrl+C"
echo "  3. Pressione Ctrl+V"
echo ""
echo "E observe o que aparece abaixo:"
echo ""
echo "--- Log do xbindkeys ---"
tail -f /tmp/xbindkeys_verbose.log 2>/dev/null || {
    echo "Log não encontrado. Verificando se xbindkeys está rodando..."
    if pgrep xbindkeys > /dev/null; then
        echo "xbindkeys está rodando, mas sem log verbose."
        echo "Execute: killall xbindkeys && xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_verbose.log 2>&1 &"
    else
        echo "xbindkeys NÃO está rodando!"
        echo "Execute: ./corrigir_definitivo_agora.sh"
    fi
}

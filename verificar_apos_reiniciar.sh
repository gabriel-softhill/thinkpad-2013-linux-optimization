#!/bin/bash
echo "🔍 Verificando após reinicialização..."
echo ""

echo "1. Verificando se xbindkeys está rodando:"
if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys está rodando (PID: $(pgrep xbindkeys))"
else
    echo "   ✗ xbindkeys NÃO está rodando!"
    echo ""
    echo "   Execute manualmente:"
    echo "     xbindkeys -f ~/.xbindkeysrc &"
    echo ""
fi

echo ""
echo "2. Teste Ctrl+C/V:"
echo "   • Selecione um texto"
echo "   • Pressione Ctrl+C"
echo "   • Pressione Ctrl+V"
echo ""
echo "Se não funcionar, execute:"
echo "   ./solucao_definitiva_teclado.sh"

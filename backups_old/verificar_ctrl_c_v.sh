#!/bin/bash
echo "🔍 Verificando Ctrl+C/V..."
echo ""

# Verificar se xbindkeys está rodando
if pgrep xbindkeys > /dev/null; then
    echo "✓ xbindkeys está rodando (PID: $(pgrep xbindkeys))"
else
    echo "✗ xbindkeys NÃO está rodando!"
    echo "  Execute: xbindkeys -f ~/.xbindkeysrc"
fi

# Verificar se xdotool está instalado
if command -v xdotool > /dev/null 2>&1; then
    echo "✓ xdotool instalado"
else
    echo "✗ xdotool NÃO instalado!"
fi

# Verificar se xclip está instalado
if command -v xclip > /dev/null 2>&1; then
    echo "✓ xclip instalado"
else
    echo "✗ xclip NÃO instalado!"
fi

echo ""
echo "🧪 TESTE RÁPIDO:"
echo "1. Selecione algum texto"
echo "2. Pressione Ctrl+C"
echo "3. Coloque o cursor em outro lugar"
echo "4. Pressione Ctrl+V"
echo ""
echo "Se não funcionar:"
echo "• Use Ctrl+Insert (copiar) e Shift+Insert (colar)"
echo "• Execute: xbindkeys -f ~/.xbindkeysrc"
echo "• Faça logout/login"

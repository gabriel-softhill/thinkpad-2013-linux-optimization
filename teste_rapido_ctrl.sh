#!/bin/bash
#
# Teste RÁPIDO de Ctrl+C/V
#

echo "🧪 TESTE RÁPIDO DE CTRL+C/V"
echo "=========================="
echo ""

# Verificar se xbindkeys está rodando
if pgrep xbindkeys > /dev/null; then
    echo "✓ xbindkeys está RODANDO (PID: $(pgrep xbindkeys))"
else
    echo "✗ xbindkeys NÃO está rodando!"
    echo ""
    echo "Execute:"
    echo "  xbindkeys -f ~/.xbindkeysrc &"
    exit 1
fi

# Verificar dependências
echo ""
echo "📦 Verificando dependências:"
if command -v xclip > /dev/null 2>&1; then
    echo "  ✓ xclip instalado"
else
    echo "  ✗ xclip NÃO instalado"
fi

if command -v xdotool > /dev/null 2>&1; then
    echo "  ✓ xdotool instalado"
else
    echo "  ✗ xdotool NÃO instalado"
fi

echo ""
echo "=========================================="
echo "🧪 INSTRUÇÕES DE TESTE:"
echo "=========================================="
echo ""
echo "TESTE 1 - No Mousepad (editor de texto):"
echo "  1. Abra o Mousepad: mousepad &"
echo "  2. Digite: 'Teste de Ctrl+C/V'"
echo "  3. Selecione o texto (com mouse ou Shift+setas)"
echo "  4. Pressione Ctrl+C"
echo "  5. Coloque o cursor em outro lugar"
echo "  6. Pressione Ctrl+V"
echo "  ✓ Deve colar o texto"
echo ""
echo "TESTE 2 - No Terminal:"
echo "  1. Execute: echo 'teste'"
echo "  2. Selecione a palavra 'teste' com o mouse"
echo "  3. Pressione Ctrl+C"
echo "  4. Coloque o cursor em outro lugar"
echo "  5. Pressione Ctrl+V (ou Shift+Insert no terminal)"
echo "  ✓ Deve colar 'teste'"
echo ""
echo "TESTE 3 - Atalhos Alternativos (SE Ctrl+C/V não funcionar):"
echo "  • Ctrl+Insert = Copiar"
echo "  • Shift+Insert = Colar"
echo ""
echo "=========================================="
echo ""

# Verificar se há erros no log
if [ -f /tmp/xbindkeys.log ]; then
    ERRORS=$(grep -i error /tmp/xbindkeys.log 2>/dev/null || echo "")
    if [ -n "$ERRORS" ]; then
        echo "⚠️  ERROS ENCONTRADOS no log:"
        echo "$ERRORS"
        echo ""
        echo "Log completo em: /tmp/xbindkeys.log"
    else
        echo "✓ Nenhum erro encontrado no log"
    fi
fi

echo ""
echo "💡 Se ainda não funcionar:"
echo "  1. Execute: xbindkeys -f ~/.xbindkeysrc"
echo "  2. Reinicie o xbindkeys: killall xbindkeys && xbindkeys -f ~/.xbindkeysrc &"
echo "  3. Faça logout/login para reiniciar tudo"
echo ""

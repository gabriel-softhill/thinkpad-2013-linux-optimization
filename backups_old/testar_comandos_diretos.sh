#!/bin/bash
#
# Testa os comandos diretamente sem xbindkeys
#

echo "🧪 Testando Comandos Diretamente"
echo "================================"
echo ""

# Teste 1: Clipboard direto
echo "1. Testando clipboard diretamente..."
echo "teste_clipboard" | xclip -selection clipboard -i 2>/dev/null && {
    CLIP=$(xclip -selection clipboard -o 2>/dev/null)
    if [ "$CLIP" = "teste_clipboard" ]; then
        echo "   ✓ Clipboard funciona"
    else
        echo "   ✗ Clipboard não funciona corretamente"
    fi
} || echo "   ✗ Erro ao testar clipboard"

# Teste 2: xdotool
echo ""
echo "2. Testando xdotool..."
if command -v xdotool > /dev/null 2>&1; then
    echo "   ✓ xdotool instalado"
    echo "   Teste: xdotool vai digitar 'teste' em 2 segundos..."
    sleep 2
    echo "teste" | xdotool type --clearmodifiers --file - 2>/dev/null && {
        echo "   ✓ xdotool funcionou"
    } || echo "   ✗ xdotool não funcionou"
else
    echo "   ✗ xdotool não instalado"
fi

# Teste 3: Primary selection
echo ""
echo "3. Testando Primary Selection..."
echo "teste_primary" | xclip -selection primary -i 2>/dev/null && {
    PRIM=$(xclip -selection primary -o 2>/dev/null)
    if [ "$PRIM" = "teste_primary" ]; then
        echo "   ✓ Primary Selection funciona"
    else
        echo "   ✗ Primary Selection não funciona"
    fi
} || echo "   ✗ Erro ao testar Primary Selection"

# Teste 4: Comando completo de copiar
echo ""
echo "4. Testando comando completo de copiar..."
echo "texto_teste" | xclip -selection primary -i 2>/dev/null
TEXT=$(xclip -selection primary -o 2>/dev/null)
if [ -n "$TEXT" ]; then
    echo -n "$TEXT" | xclip -selection clipboard -i 2>/dev/null
    CLIP_TEST=$(xclip -selection clipboard -o 2>/dev/null)
    if [ "$CLIP_TEST" = "$TEXT" ]; then
        echo "   ✓ Comando de copiar funciona"
    else
        echo "   ✗ Comando de copiar não funciona"
    fi
else
    echo "   ✗ Não foi possível obter texto da primary selection"
fi

echo ""
echo "=================================="
echo "Se todos os testes passarem, o problema é o xbindkeys não capturar"
echo ""

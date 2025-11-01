#!/bin/bash
#
# Diagnóstico completo de problemas de teclado
#

echo "🔍 Diagnóstico completo de problemas de teclado..."
echo ""

# Verificar dispositivo de teclado
echo "📱 Dispositivo de teclado:"
KEYBOARD_ID=$(xinput list | grep -i "keyboard" | grep -v "virtual\|test" | grep -oP 'id=\K[0-9]+' | head -1)
KEYBOARD_NAME=$(xinput list --name-only | grep -i "keyboard" | grep -v "virtual\|test" | head -1)

if [ -n "$KEYBOARD_ID" ] && [ -n "$KEYBOARD_NAME" ]; then
    echo "   Detectado: $KEYBOARD_NAME (ID: $KEYBOARD_ID)"
    echo ""
    echo "   Propriedades do teclado:"
    xinput list-props "$KEYBOARD_NAME" | grep -iE "enabled|layout|repeat" | head -10
else
    echo "   ⚠️  Não foi possível detectar teclado físico"
fi

echo ""
echo "⌨️  Layout do teclado:"
CURRENT_LAYOUT=$(setxkbmap -print 2>/dev/null | grep -oP 'xkb_symbols.*include "\K[^"]+' || echo "N/A")
echo "   Layout: $CURRENT_LAYOUT"

# Verificar opções do teclado
CURRENT_OPTIONS=$(setxkbmap -query 2>/dev/null | grep options || echo "N/A")
echo "   Opções: $CURRENT_OPTIONS"

echo ""
echo "🔧 Configurações do XFCE:"
echo "   Compositor: $(xfconf-query -c xfwm4 -p /general/compositing_manager 2>/dev/null || echo 'N/A')"
echo "   Click to focus: $(xfconf-query -c xfwm4 -p /general/click_to_focus 2>/dev/null || echo 'N/A')"
echo "   Focus new windows: $(xfconf-query -c xfwm4 -p /general/focus_new 2>/dev/null || echo 'N/A')"
echo "   Raise on focus: $(xfconf-query -c xfwm4 -p /general/raise_on_focus 2>/dev/null || echo 'N/A')"

echo ""
echo "⌨️  Testando teclas especiais..."
echo "   Pressione as seguintes teclas para testar:"
echo "   • Ctrl + qualquer letra"
echo "   • Shift + qualquer letra"
echo "   • Alt + qualquer letra"
echo ""

# Verificar se há plugins ou configurações que podem estar interferindo
echo "🔍 Verificando plugins do XFCE que podem interferir..."
if [ -d "$HOME/.config/xfce4/panel" ]; then
    echo "   Plugins do painel detectados"
    ls "$HOME/.config/xfce4/panel" 2>/dev/null | head -5
fi

echo ""
echo "💡 Próximos passos:"
echo "   1. Execute: ./corrigir_teclado_completo.sh"
echo "   2. Se não funcionar, teste em outro aplicativo"
echo "   3. Verifique se o problema é específico de um app"
echo ""

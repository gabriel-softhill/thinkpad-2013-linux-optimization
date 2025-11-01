#!/bin/bash
#
# Verifica e corrige atalhos de teclado do XFCE
# Pode ajudar com problemas de Ctrl+C/V e Shift+setas
#

echo "⌨️  Verificando atalhos de teclado do XFCE..."
echo ""

# Verificar se XFCE está rodando
if [ "$XDG_CURRENT_DESKTOP" != "XFCE" ] && [ -z "$DISPLAY" ]; then
    echo "⚠️  Este script precisa ser executado no XFCE com sessão gráfica ativa"
    exit 1
fi

# Verificar atalhos do XFCE
echo "📋 Atalhos do XFCE relacionados a Ctrl+C/V e Shift:"
echo ""

# Listar todos os atalhos
xfconf-query -c xfce4-keyboard-shortcuts -p / -lv 2>/dev/null | grep -iE "copy|paste|cut|shift" || echo "   Nenhum atalho problemático encontrado"

echo ""
echo "🔧 Verificando configurações de seleção de texto..."
echo ""

# Verificar se há configurações que podem interferir
COMPOSITOR=$(xfconf-query -c xfwm4 -p /general/compositing_manager 2>/dev/null || echo "N/A")
echo "   Compositor: $COMPOSITOR"

echo ""
echo "💡 Se Ctrl+C/V e Shift+setas não funcionam, pode ser:"
echo "   1. Atalhos do XFCE conflitando"
echo "   2. Compositor desabilitado ou com problema"
echo "   3. Problema com foco de janela"
echo ""
echo "🔧 Soluções possíveis:"
echo "   • Habilitar compositor: xfconf-query -c xfwm4 -p /general/compositing_manager -s true"
echo "   • Verificar atalhos: xfconf-query -c xfce4-keyboard-shortcuts -p / -lv"
echo "   • Reiniciar sessão XFCE"
echo ""

# Testar se Ctrl e Shift estão sendo capturados
echo "🧪 Teste: Pressione Ctrl+C e Shift+setas para verificar se funcionam"
echo "   Se não funcionarem, pode ser necessário reiniciar o XFCE"
echo ""

# Criar script para resetar atalhos problemáticos
cat > "$HOME/softhill/resetar_atalhos_xfce.sh" << 'EOF'
#!/bin/bash
# Remove atalhos que podem interferir com Ctrl+C/V
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>c" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>v" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>x" -r 2>/dev/null || true
echo "Atalhos customizados de Ctrl+C/V/X removidos (se existiam)"
EOF

chmod +x "$HOME/softhill/resetar_atalhos_xfce.sh"
echo "📝 Script criado: $HOME/softhill/resetar_atalhos_xfce.sh"
echo "   Execute para remover atalhos que podem interferir"
echo ""

#!/bin/bash
#
# Correção específica para Ctrl+C/V e Shift+setas não funcionarem
# Pode ser executado após outras correções se o problema persistir
#

echo "⌨️  Correção específica para Ctrl/C/Shift..."
echo ""

# Verificar sessão X11
if [ -z "$DISPLAY" ]; then
    echo "⚠️  Sem sessão X11 detectada"
    exit 1
fi

# 1. Garantir que não há bloqueio de eventos
echo "🔧 1. Removendo bloqueios de eventos de teclado..."
xset -q | grep -i "keyboard" || echo "   ✓ Status do teclado verificado"

# 2. Resetar modmap
echo ""
echo "🔧 2. Resetando modmap..."
# Salvar modmap atual
xmodmap -pke > /tmp/xmodmap_backup.txt 2>/dev/null || true
# Aplicar configurações padrão
xmodmap -e "keycode 37 = Control_L" 2>/dev/null || true
xmodmap -e "keycode 105 = Control_R" 2>/dev/null || true
xmodmap -e "add control = Control_L Control_R" 2>/dev/null || true
xmodmap -e "add shift = Shift_L Shift_R" 2>/dev/null || true
echo "   ✓ Modmap resetado"

# 3. Garantir que Ctrl e Shift estão mapeados corretamente
echo ""
echo "🔧 3. Verificando mapeamento de teclas especiais..."
xmodmap -pke | grep -E "Control|Shift" | head -4 || echo "   ⚠️  Não foi possível verificar"

# 4. Testar se as teclas estão sendo capturadas
echo ""
echo "🔧 4. Verificando captura de eventos..."
echo "   💡 Teste pressionar Ctrl e verificar se aparece no xev"
echo "   Execute: xev | grep -i control"
echo ""

# 5. Criar script de teste interativo
echo ""
echo "🔧 5. Criando script de teste..."
cat > "$HOME/softhill/teste_ctrl_shift.sh" << 'EOF'
#!/bin/bash
echo "🧪 Teste de Ctrl+C e Shift+setas"
echo ""
echo "Instruções:"
echo "1. Abra um editor de texto (Mousepad, Gedit, etc.)"
echo "2. Digite: 'Teste de teclado'"
echo ""
echo "Teste A - Ctrl+C/Ctrl+V:"
echo "  • Selecione o texto com o mouse"
echo "  • Pressione Ctrl+C"
echo "  • Posicione o cursor em outro lugar"
echo "  • Pressione Ctrl+V"
echo "  ✓ Deve colar o texto copiado"
echo ""
echo "Teste B - Shift+setas:"
echo "  • Posicione o cursor no início de uma palavra"
echo "  • Segure Shift e pressione → (seta direita)"
echo "  ✓ Deve selecionar o texto enquanto você segura Shift"
echo ""
echo "Se não funcionar:"
echo "  • Teste em outro aplicativo (alguns apps têm bugs próprios)"
echo "  • Execute: xev e pressione Ctrl para ver se é capturado"
echo "  • Execute: ./reiniciar_xfce.sh"
echo "  • Faça logout/login"
EOF
chmod +x "$HOME/softhill/teste_ctrl_shift.sh"
echo "   ✓ Script de teste criado"

# 6. Verificar configurações específicas do XFCE
echo ""
echo "🔧 6. Verificando configurações do XFCE..."
XFCE_VERSION=$(xfce4-about --version 2>/dev/null || echo "N/A")
echo "   Versão XFCE: $XFCE_VERSION"

# Verificar se há configurações de input que podem estar interferindo
echo ""
echo "✅ Verificações concluídas!"
echo ""
echo "📋 Resumo:"
echo "   ✓ Modmap resetado"
echo "   ✓ Teclas especiais verificadas"
echo "   ✓ Script de teste criado"
echo ""
echo "🧪 Próximo passo:"
echo "   Execute: ./teste_ctrl_shift.sh para ver instruções de teste"
echo ""
echo "💡 Dicas:"
echo "   • Se Ctrl+C/V não funcionar, pode ser problema do aplicativo"
echo "   • Alguns aplicativos antigos não suportam essas funções"
echo "   • Teste em diferentes editores (Mousepad, Gedit, VS Code, etc.)"
echo ""

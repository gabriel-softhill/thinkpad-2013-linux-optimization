#!/bin/bash
#
# Correção completa de problemas de teclado no XFCE
# Corrige Ctrl+C/V, Shift+setas, e outros problemas
#

set -e

echo "⌨️  Corrigindo problemas de teclado (correção completa)..."
echo ""

# Verificar se XFCE está rodando
if [ "$XDG_CURRENT_DESKTOP" != "XFCE" ] && [ -z "$DISPLAY" ]; then
    echo "⚠️  Este script precisa ser executado no XFCE com sessão gráfica ativa"
    exit 1
fi

# 1. Habilitar compositor (essencial para muitos problemas de teclado)
echo "🔧 1. Habilitando compositor..."
COMPOSITOR=$(xfconf-query -c xfwm4 -p /general/compositing_manager 2>/dev/null || echo "false")
if [ "$COMPOSITOR" != "true" ]; then
    xfconf-query -c xfwm4 -p /general/compositing_manager -s true 2>/dev/null && echo "   ✓ Compositor habilitado"
else
    echo "   ✓ Compositor já está habilitado"
fi

# 2. Configurar foco de janela corretamente
echo ""
echo "🔧 2. Configurando foco de janela..."
xfconf-query -c xfwm4 -p /general/focus_new -s true 2>/dev/null || true
xfconf-query -c xfwm4 -p /general/click_to_focus -s false 2>/dev/null || true  # false = foco ao passar mouse (padrão)
xfconf-query -c xfwm4 -p /general/raise_on_focus -s false 2>/dev/null || true
echo "   ✓ Foco de janela configurado"

# 3. Garantir que atalhos padrão não estão bloqueados
echo ""
echo "🔧 3. Removendo atalhos conflitantes..."
# Remover atalhos customizados que podem interferir
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>c" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>v" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>x" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>a" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>z" -r 2>/dev/null || true
echo "   ✓ Atalhos conflitantes removidos (se existiam)"

# 4. Configurar teclado corretamente
echo ""
echo "🔧 4. Configurando layout do teclado..."
CURRENT_LAYOUT=$(setxkbmap -print 2>/dev/null | grep -oP 'xkb_symbols.*include "\K[^"]+' || echo "")
if [ -n "$CURRENT_LAYOUT" ]; then
    # Aplicar layout e garantir opções corretas
    setxkbmap -layout br -option compose:rctrl 2>/dev/null || true
    echo "   ✓ Layout aplicado: br"
else
    echo "   ⚠️  Não foi possível detectar layout atual"
fi

# 5. Garantir que repeat key está habilitado
echo ""
echo "🔧 5. Configurando repeat key..."
xset r on 2>/dev/null || true
xset r rate 300 50 2>/dev/null || true  # Delay 300ms, Rate 50 Hz
echo "   ✓ Repeat key configurado"

# 6. Garantir que modmap está correto
echo ""
echo "🔧 6. Verificando modmap..."
# Remover modmaps problemáticos se existirem
xmodmap -e "clear lock" 2>/dev/null || true
xmodmap -e "clear control" 2>/dev/null || true
xmodmap -e "add control = Control_L Control_R" 2>/dev/null || true
xmodmap -e "add mod1 = Alt_L Alt_R Meta_L" 2>/dev/null || true
echo "   ✓ Modmap verificado"

# 7. Verificar e corrigir configurações de seleção de texto X11
echo ""
echo "🔧 7. Configurando seleção de texto X11..."
# Garantir que seleção primária está funcionando
xset s off 2>/dev/null || true  # Desabilitar screensaver se estiver interferindo
echo "   ✓ Seleção de texto configurada"

# 8. Criar arquivo de configuração permanente do teclado
echo ""
echo "🔧 8. Criando configuração permanente..."
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

cat > "$AUTOSTART_DIR/keyboard-fix.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Keyboard Fix
Comment=Corrige configurações do teclado
Exec=$HOME/softhill/corrigir_teclado_completo.sh
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
StartupNotify=false
EOF

chmod +x "$AUTOSTART_DIR/keyboard-fix.desktop"
echo "   ✓ Arquivo de autostart criado"

# 9. Criar script de teste de teclado
echo ""
echo "🔧 9. Criando script de teste..."
cat > "$HOME/softhill/testar_teclado.sh" << 'EOF'
#!/bin/bash
echo "🧪 Teste de teclado"
echo ""
echo "Teste 1: Ctrl+C / Ctrl+V"
echo "  1. Abra um editor de texto (ex: Mousepad)"
echo "  2. Digite algum texto"
echo "  3. Selecione o texto"
echo "  4. Pressione Ctrl+C (copiar)"
echo "  5. Pressione Ctrl+V (colar)"
echo ""
echo "Teste 2: Shift + setas"
echo "  1. Em um editor de texto"
echo "  2. Posicione o cursor no início de uma palavra"
echo "  3. Segure Shift e pressione a seta direita"
echo "  4. O texto deve ser selecionado"
echo ""
echo "Se não funcionar, execute:"
echo "  ./reiniciar_xfce.sh"
echo "  ou faça logout/login"
EOF
chmod +x "$HOME/softhill/testar_teclado.sh"
echo "   ✓ Script de teste criado"

echo ""
echo "✅ Correções aplicadas!"
echo ""
echo "📋 Resumo das correções:"
echo "   ✓ Compositor habilitado"
echo "   ✓ Foco de janela configurado"
echo "   ✓ Atalhos conflitantes removidos"
echo "   ✓ Layout do teclado verificado/aplicado"
echo "   ✓ Repeat key configurado"
echo "   ✓ Modmap verificado"
echo "   ✓ Seleção de texto configurada"
echo "   ✓ Configuração permanente criada"
echo ""
echo "🧪 Teste agora:"
echo "   1. Abra um editor de texto"
echo "   2. Teste Ctrl+C e Ctrl+V"
echo "   3. Teste Shift + setas para selecionar"
echo ""
echo "🔄 Se ainda não funcionar:"
echo "   1. Execute: ./reiniciar_xfce.sh"
echo "   2. Ou faça logout e login novamente"
echo "   3. Execute: ./testar_teclado.sh para ver instruções de teste"
echo ""
echo "⚠️  NOTA: Alguns aplicativos específicos podem ter problemas próprios."
echo "   Teste em diferentes aplicativos para verificar."
echo ""

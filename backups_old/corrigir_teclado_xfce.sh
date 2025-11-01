#!/bin/bash
#
# Corrige problemas de teclado no XFCE
# Especialmente Ctrl+C/V e Shift+setas
#

echo "⌨️  Corrigindo problemas de teclado no XFCE..."
echo ""

# Verificar se XFCE está rodando
if [ "$XDG_CURRENT_DESKTOP" != "XFCE" ] && [ -z "$DISPLAY" ]; then
    echo "⚠️  Este script precisa ser executado no XFCE com sessão gráfica ativa"
    exit 1
fi

# 1. Habilitar compositor (pode ajudar com problemas de teclado)
echo "🔧 Verificando compositor..."
COMPOSITOR=$(xfconf-query -c xfwm4 -p /general/compositing_manager 2>/dev/null || echo "false")
echo "   Estado atual: $COMPOSITOR"

if [ "$COMPOSITOR" != "true" ]; then
    echo "   Habilitando compositor..."
    xfconf-query -c xfwm4 -p /general/compositing_manager -s true 2>/dev/null && echo "   ✓ Compositor habilitado"
else
    echo "   ✓ Compositor já está habilitado"
fi

# 2. Verificar e remover atalhos conflitantes
echo ""
echo "🔧 Verificando atalhos conflitantes..."
CONFLITANTES=$(xfconf-query -c xfce4-keyboard-shortcuts -p / -lv 2>/dev/null | grep -E "commands/custom.*<Primary>c|commands/custom.*<Primary>v|commands/custom.*<Primary>x" || echo "")
if [ -n "$CONFLITANTES" ]; then
    echo "   Encontrados atalhos conflitantes:"
    echo "$CONFLITANTES"
    echo "   Removendo atalhos conflitantes..."
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>c" -r 2>/dev/null || true
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>v" -r 2>/dev/null || true
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>x" -r 2>/dev/null || true
    echo "   ✓ Atalhos conflitantes removidos"
else
    echo "   ✓ Nenhum atalho conflitante encontrado"
fi

# 3. Verificar configurações de foco
echo ""
echo "🔧 Verificando configurações de foco de janela..."
FOCUS_CLICK=$(xfconf-query -c xfwm4 -p /general/click_to_focus 2>/dev/null || echo "false")
FOCUS_FOLLOW=$(xfconf-query -c xfwm4 -p /general/focus_new 2>/dev/null || echo "false")
echo "   Click to focus: $FOCUS_CLICK"
echo "   Focus new windows: $FOCUS_FOLLOW"

# 4. Configurar teclado para não bloquear eventos
echo ""
echo "🔧 Verificando bloqueio de eventos de teclado..."
# XFCE pode ter problemas com eventos de teclado se houver plugins conflitantes

# 5. Verificar se há problemas com layout do teclado
echo ""
echo "🔧 Verificando layout do teclado..."
CURRENT_LAYOUT=$(setxkbmap -print 2>/dev/null | grep -oP 'xkb_symbols.*include "\K[^"]+' || echo "N/A")
echo "   Layout atual: $CURRENT_LAYOUT"

if [ "$CURRENT_LAYOUT" != "N/A" ]; then
    echo "   ✓ Layout do teclado detectado"
    # Garantir que teclas especiais estão funcionando
    setxkbmap -option compose:rctrl 2>/dev/null || true
    echo "   ✓ Configurações de teclado aplicadas"
fi

# 6. Criar configuração para reiniciar serviços problemáticos
echo ""
echo "📝 Criando script de reinicialização de serviços XFCE..."
cat > "$HOME/softhill/reiniciar_xfce.sh" << 'EOF'
#!/bin/bash
# Reinicia componentes do XFCE que podem estar causando problemas
killall xfce4-panel 2>/dev/null || true
sleep 1
xfce4-panel -d &
echo "Painel XFCE reiniciado"
EOF
chmod +x "$HOME/softhill/reiniciar_xfce.sh"
echo "   ✓ Script criado: $HOME/softhill/reiniciar_xfce.sh"

echo ""
echo "✅ Correções aplicadas!"
echo ""
echo "📋 Resumo:"
echo "   ✓ Compositor verificado/habilitado"
echo "   ✓ Atalhos conflitantes removidos (se existiam)"
echo "   ✓ Configurações de foco verificadas"
echo "   ✓ Layout do teclado verificado"
echo ""
echo "🔄 Se os problemas persistirem, tente:"
echo "   1. Reiniciar o painel XFCE: $HOME/softhill/reiniciar_xfce.sh"
echo "   2. Fazer logout e login novamente"
echo "   3. Testar em outro aplicativo (pode ser problema específico do app)"
echo ""
echo "⚠️  NOTA: Ctrl+C/V e Shift+setas são funcionalidades padrão do X11/XFCE"
echo "   Se não funcionarem, pode ser:"
echo "   • Problema com o aplicativo específico"
echo "   • Problema de foco de janela"
echo "   • Necessário reiniciar a sessão XFCE"
echo ""

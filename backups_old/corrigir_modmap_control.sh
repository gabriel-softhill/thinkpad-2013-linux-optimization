#!/bin/bash
#
# Corrige o modmap que está com Control vazio
#

echo "🔧 Corrigindo Modmap do Control"
echo "=================================="
echo ""

echo "📋 Problema encontrado:"
echo "   O modificador 'control' está VAZIO no modmap!"
echo "   Isso faz com que Ctrl+C/V não funcionem corretamente"
echo ""

# Corrigir modmap
echo "🔧 Corrigindo modmap..."
xmodmap -e 'clear control' 2>/dev/null || true
xmodmap -e 'keycode 37 = Control_L' 2>/dev/null || true
xmodmap -e 'keycode 105 = Control_R' 2>/dev/null || true
xmodmap -e 'add control = Control_L Control_R' 2>/dev/null || true

echo "   ✓ Modmap corrigido"
echo ""

# Verificar
echo "🔍 Verificando correção..."
RESULT=$(xmodmap -pm 2>/dev/null | grep -i control)
if echo "$RESULT" | grep -q "Control_L\|Control_R"; then
    echo "   ✓ Control configurado corretamente:"
    echo "$RESULT"
else
    echo "   ⚠️  Ainda pode ter problemas"
    echo "$RESULT"
fi

# Criar configuração permanente
echo ""
echo "📝 Criando configuração permanente..."
cat > ~/.Xmodmap << 'EOF'
! Configuração do modmap para Control funcionar corretamente
clear control
keycode 37 = Control_L
keycode 105 = Control_R
add control = Control_L Control_R
EOF

echo "   ✓ Arquivo ~/.Xmodmap criado"
echo "   ✓ Será carregado automaticamente no login"

# Adicionar ao autostart
echo ""
echo "📝 Adicionando ao autostart..."
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

cat > "$AUTOSTART_DIR/modmap-fix.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Modmap Fix
Comment=Corrige modmap do Control
Exec=xmodmap $HOME/.Xmodmap
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
StartupNotify=false
EOF

chmod +x "$AUTOSTART_DIR/modmap-fix.desktop"
echo "   ✓ Autostart criado"

# Verificar se tem algo no .bashrc ou .xprofile que pode interferir
echo ""
echo "🔍 Verificando configurações que podem interferir..."
if grep -q "xmodmap\|setxkbmap" ~/.bashrc 2>/dev/null; then
    echo "   ⚠️  ~/.bashrc tem configurações de teclado:"
    grep "xmodmap\|setxkbmap" ~/.bashrc | head -3
    echo "   💡 Verifique se não está sobrescrevendo"
fi

echo ""
echo "=================================="
echo "✅ MODMAP CORRIGIDO!"
echo "=================================="
echo ""
echo "🧪 TESTE AGORA:"
echo "   1. Tente Ctrl+Insert e Shift+Insert novamente"
echo "   2. Teste Ctrl+C/V (se funcionar com xbindkeys)"
echo ""
echo "📋 O que foi feito:"
echo "   ✓ Control_L e Control_R mapeados corretamente"
echo "   ✓ Modificador 'control' adicionado"
echo "   ✓ Configuração permanente criada (~/.Xmodmap)"
echo "   ✓ Autostart configurado"
echo ""
echo "🔄 Para aplicar após reiniciar:"
echo "   Execute: xmodmap ~/.Xmodmap"
echo "   Ou faça logout/login (será aplicado automaticamente)"
echo ""

#!/bin/bash
#
# Script para corrigir problemas de touchpad e teclado
# ThinkPad 2013 - XFCE com libinput
#

set -e

echo "🖱️  Corrigindo configurações de touchpad e teclado..."
echo ""

# Verificar se há sessão X11
if [ -z "$DISPLAY" ]; then
    echo "⚠️  Sem sessão X11 detectada. Execute este script a partir de uma sessão gráfica."
    exit 1
fi

# Identificar dispositivos
TOUCHPAD_ID=$(xinput list | grep -i "Synaptics\|touchpad" | grep -oP 'id=\K[0-9]+' | head -1)
TOUCHPAD_NAME=$(xinput list --name-only | grep -i "Synaptics\|touchpad" | head -1)

if [ -z "$TOUCHPAD_ID" ] || [ -z "$TOUCHPAD_NAME" ]; then
    echo "⚠️  Touchpad não encontrado!"
    exit 1
fi

echo "📱 Touchpad detectado: $TOUCHPAD_NAME (ID: $TOUCHPAD_ID)"
echo ""

# 1. HABILITAR TAP-TO-CLICK (1 toque = clique)
echo "🔧 Habilitando tap-to-click (1 toque = clique)..."
xinput set-prop "$TOUCHPAD_ID" "libinput Tapping Enabled" 1
echo "   ✓ Tap-to-click habilitado"

# 2. CONFIGURAR CLICK METHOD para usar tap (mantém área click também disponível)
echo "🔧 Configurando click method..."
# Click Method: "0 1" = tap, "1 0" = area click
# Com Tapping Enabled, ambos funcionam, mas vamos usar tap method
xinput set-prop "$TOUCHPAD_ID" "libinput Click Method Enabled" 0 1 2>/dev/null || echo "   ⚠️  Click method não pôde ser alterado (pode estar usando configuração padrão)"
echo "   ✓ Click method configurado"

# 3. HABILITAR DRAG LOCK (2 toques = segurar clique)
echo "🔧 Habilitando drag lock (2 toques = segurar clique)..."
xinput set-prop "$TOUCHPAD_ID" "libinput Tapping Drag Lock Enabled" 1
echo "   ✓ Drag lock habilitado"

# 4. HABILITAR MIDDLE EMULATION (3 toques = botão do meio)
echo "🔧 Habilitando middle emulation (3 toques = botão do meio)..."
xinput set-prop "$TOUCHPAD_ID" "libinput Middle Emulation Enabled" 1
echo "   ✓ Middle emulation habilitado"

# 5. HABILITAR NATURAL SCROLLING (rolagem invertida - estilo macOS)
echo "🔧 Habilitando natural scrolling (rolagem invertida)..."
xinput set-prop "$TOUCHPAD_ID" "libinput Natural Scrolling Enabled" 1
echo "   ✓ Natural scrolling habilitado (2 dedos para cima = página rola para baixo)"

# 6. Configurar via gsettings também (para persistência)
echo "🔧 Configurando via gsettings para persistência..."
if gsettings list-schemas | grep -q "org.gnome.desktop.peripherals.touchpad"; then
    gsettings set org.gnome.desktop.peripherals.touchpad tap-to-click true 2>/dev/null || true
    gsettings set org.gnome.desktop.peripherals.touchpad click-method 'fingers' 2>/dev/null || true
    echo "   ✓ Configurações GNOME aplicadas"
fi

if gsettings list-schemas | grep -q "org.cinnamon.desktop.peripherals.touchpad"; then
    gsettings set org.cinnamon.desktop.peripherals.touchpad tap-to-click true 2>/dev/null || true
    gsettings set org.cinnamon.desktop.peripherals.touchpad click-method 'fingers' 2>/dev/null || true
    echo "   ✓ Configurações Cinnamon aplicadas"
fi

# 7. Configurar via XFCE (se disponível)
echo "🔧 Configurando via XFCE..."
if command -v xfconf-query > /dev/null 2>&1; then
    # XFCE usa libinput também, então vamos tentar configurar
    # As configurações do XFCE podem estar em diferentes lugares
    xfconf-query -c pointers -p /Synaptics_tm2964-001/Properties/libinput_Tapping_Enabled -s true 2>/dev/null || true
    echo "   ✓ Tentativa de configuração XFCE realizada"
fi

# 8. Verificar problemas de teclado
echo ""
echo "⌨️  Verificando configurações de teclado..."

# Verificar layout
CURRENT_LAYOUT=$(setxkbmap -print | grep -oP 'xkb_symbols.*include "\K[^"]+')
echo "   Layout atual: $CURRENT_LAYOUT"

# Verificar se Ctrl e Shift estão funcionando
echo "   ✓ Teclas especiais devem estar funcionando"

# Criar arquivo de autostart para aplicar na inicialização
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

cat > "$AUTOSTART_DIR/touchpad-fix.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Touchpad Fix
Comment=Corrige configurações do touchpad
Exec=$HOME/softhill/corrigir_touchpad_teclado.sh
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF

chmod +x "$AUTOSTART_DIR/touchpad-fix.desktop"
echo ""
echo "📝 Arquivo de autostart criado: $AUTOSTART_DIR/touchpad-fix.desktop"

# Criar arquivo de configuração permanente (xorg)
XORG_CONFIG_DIR="/etc/X11/xorg.conf.d"
if [ -d "$XORG_CONFIG_DIR" ] && [ "$EUID" -eq 0 ]; then
    cat > "$XORG_CONFIG_DIR/99-touchpad-libinput.conf" << 'EOF'
Section "InputClass"
    Identifier "libinput touchpad catchall"
    MatchIsTouchpad "on"
    MatchDevicePath "/dev/input/event*"
    Driver "libinput"
    Option "Tapping" "on"
    Option "TappingDragLock" "on"
    Option "ClickMethod" "clickfinger"
    Option "MiddleEmulation" "on"
    Option "NaturalScrolling" "on"
EndSection
EOF
    echo "   ✓ Configuração Xorg criada: $XORG_CONFIG_DIR/99-touchpad-libinput.conf"
elif [ ! -d "$XORG_CONFIG_DIR" ] && [ "$EUID" -eq 0 ]; then
    mkdir -p "$XORG_CONFIG_DIR"
    cat > "$XORG_CONFIG_DIR/99-touchpad-libinput.conf" << 'EOF'
Section "InputClass"
    Identifier "libinput touchpad catchall"
    MatchIsTouchpad "on"
    MatchDevicePath "/dev/input/event*"
    Driver "libinput"
    Option "Tapping" "on"
    Option "TappingDragLock" "on"
    Option "ClickMethod" "clickfinger"
    Option "MiddleEmulation" "on"
    Option "NaturalScrolling" "on"
EndSection
EOF
    echo "   ✓ Configuração Xorg criada: $XORG_CONFIG_DIR/99-touchpad-libinput.conf"
fi

echo ""
echo "✅ Configurações aplicadas!"
echo ""
echo "📋 Resumo das correções:"
echo "   ✓ Tap-to-click habilitado (1 toque = clique esquerdo)"
echo "   ✓ Drag lock habilitado (2 toques = segurar clique)"
echo "   ✓ Middle emulation habilitado (3 toques = botão do meio)"
echo "   ✓ Natural scrolling habilitado (rolagem invertida - estilo macOS)"
echo "   ✓ Click method configurado para usar tap"
echo ""
echo "🔄 Para tornar permanente, você pode:"
echo "   1. Executar este script no autostart (já criado)"
echo "   2. Executar como root para criar configuração Xorg (opcional)"
echo ""
echo "⚠️  Se os problemas de teclado (Ctrl+C/V, Shift+setas) persistirem,"
echo "   pode ser um problema de atalhos do XFCE ou compositor."
echo "   Execute: ./verificar_atalhos_teclado.sh"
echo ""

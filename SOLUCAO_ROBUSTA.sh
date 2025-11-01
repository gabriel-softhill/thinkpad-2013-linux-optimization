#!/bin/bash
#
# Solução ROBUSTA que não para de funcionar
# Inclui monitor automático
#

echo "🛡️  SOLUÇÃO ROBUSTA - Não Para de Funcionar"
echo "============================================"
echo ""

# 1. Restaurar configuração
echo "1. Restaurando configuração..."
killall xbindkeys 2>/dev/null || true
sleep 1

cat > ~/.xbindkeysrc << 'EOF'
# Configuração ROBUSTA - Todos os atalhos

# Ctrl+X - Cortar
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null; xdotool key Delete 2>/dev/null || true; fi'"
  Control + x

# Ctrl+C - Copiar
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  Control + c

# Ctrl+V - Colar
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null"
  Control + v

# Ctrl+Insert - Copiar (alternativa)
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  Control + Insert

# Shift+Insert - Colar (alternativa)
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null"
  Shift + Insert
EOF

echo "   ✓ Configuração criada"

# 2. Iniciar xbindkeys
echo ""
echo "2. Iniciando xbindkeys..."
xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_robusto.log 2>&1 &
sleep 2

if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys iniciado (PID: $(pgrep xbindkeys))"
else
    xbindkeys -f ~/.xbindkeysrc &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ Erro ao iniciar"
        exit 1
    fi
fi

# 3. Iniciar monitor automático
echo ""
echo "3. Iniciando monitor automático..."
killall monitor_automatico.sh 2>/dev/null || true
sleep 1

nohup bash "$HOME/softhill/monitor_automatico.sh" > /tmp/monitor_auto.log 2>&1 &
MONITOR_PID=$!
sleep 1

if ps -p $MONITOR_PID > /dev/null 2>&1; then
    echo "   ✓ Monitor automático iniciado (PID: $MONITOR_PID)"
    echo "   ✓ Verifica a cada 10 segundos se xbindkeys está rodando"
    echo "   ✓ Reinicia automaticamente se parar"
else
    echo "   ⚠️  Monitor não iniciou (mas xbindkeys está rodando)"
fi

# 4. Configurar autostart completo
echo ""
echo "4. Configurando autostart completo..."
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

cat > "$AUTOSTART_DIR/xbindkeys-completo.desktop" << EOF
[Desktop Entry]
Type=Application
Name=xbindkeys Completo
Comment=Atalhos de teclado com monitor automático
Exec=sh -c 'sleep 3 && xbindkeys -f $HOME/.xbindkeysrc > /tmp/xbindkeys_startup.log 2>&1 & sleep 2 && bash $HOME/softhill/monitor_automatico.sh > /tmp/monitor_startup.log 2>&1 &'
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
X-XFCE-Autostart-enabled=true
StartupNotify=false
EOF

chmod +x "$AUTOSTART_DIR/xbindkeys-completo.desktop"
echo "   ✓ Autostart completo criado"

echo ""
echo "============================================"
echo "✅ SOLUÇÃO ROBUSTA APLICADA!"
echo "============================================"
echo ""
echo "📋 Status:"
echo "   ✓ xbindkeys: $(pgrep xbindkeys | wc -l) processo(s)"
echo "   ✓ Monitor automático: $(pgrep -f monitor_automatico.sh | wc -l) processo(s)"
echo ""
echo "📋 Atalhos configurados:"
echo "   ✓ Ctrl+X = Cortar"
echo "   ✓ Ctrl+C = Copiar"
echo "   ✓ Ctrl+V = Colar"
echo "   ✓ Ctrl+Insert = Copiar (alternativa)"
echo "   ✓ Shift+Insert = Colar (alternativa)"
echo ""
echo "🛡️  Monitor Automático:"
echo "   • Verifica a cada 10 segundos se xbindkeys está rodando"
echo "   • Reinicia automaticamente se parar"
echo "   • Log em: /tmp/xbindkeys_auto_restart.log"
echo ""
echo "🧪 TESTE AGORA:"
echo "   Ctrl+X, Ctrl+C, Ctrl+V devem funcionar!"
echo ""

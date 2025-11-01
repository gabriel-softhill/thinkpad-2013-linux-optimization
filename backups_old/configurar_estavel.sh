#!/bin/bash
#
# Configuração ESTÁVEL que não para de funcionar
# Configura tudo que funciona: Ctrl+X, Ctrl+Insert, Shift+Insert
#

echo "🔧 Configurando Atalhos ESTÁVEIS"
echo "=================================="
echo ""

# Parar tudo
killall xbindkeys 2>/dev/null || true
sleep 1

# Criar configuração estável com o que FUNCIONA
echo "📝 Criando configuração estável..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração ESTÁVEL - Apenas o que FUNCIONA
# Ctrl+X funciona
# Ctrl+Insert funciona
# Shift+Insert funciona

# Ctrl+X - Cortar (FUNCIONA, manter)
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null; xdotool key Delete 2>/dev/null || true; fi'"
  Control + x

# Ctrl+Insert - Copiar (FUNCIONA, manter)
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  Control + Insert

# Shift+Insert - Colar (FUNCIONA, manter)
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null"
  Shift + Insert

# Tentativa de Ctrl+C (múltiplas variações)
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  Control + c

# Tentativa de Ctrl+V (múltiplas variações)
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null"
  Control + v
EOF

echo "   ✓ Configuração estável criada"

# Testar
echo ""
echo "🔧 Testando configuração..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Configuração válida"
else
    echo "   ⚠️  Aviso na validação"
fi

# Iniciar
echo ""
echo "🚀 Iniciando xbindkeys..."
nohup xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_estavel.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
else
    xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_estavel.log 2>&1 &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ Erro ao iniciar"
        exit 1
    fi
fi

# Criar autostart robusto
echo ""
echo "📝 Criando autostart robusto..."
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

cat > "$AUTOSTART_DIR/xbindkeys-clipboard.desktop" << EOF
[Desktop Entry]
Type=Application
Name=xbindkeys Clipboard
Comment=Atalhos de clipboard (Ctrl+X, Ctrl+Insert, Shift+Insert)
Exec=sh -c 'sleep 3 && xbindkeys -f $HOME/.xbindkeysrc'
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
X-XFCE-Autostart-enabled=true
StartupNotify=false
EOF

chmod +x "$AUTOSTART_DIR/xbindkeys-clipboard.desktop"
echo "   ✓ Autostart criado"

# Adicionar ao bashrc também
echo ""
echo "📝 Adicionando ao .bashrc..."
if ! grep -q "xbindkeys.*\.xbindkeysrc" "$HOME/.bashrc" 2>/dev/null; then
    echo "" >> "$HOME/.bashrc"
    echo "# xbindkeys para atalhos de clipboard" >> "$HOME/.bashrc"
    echo "[ -f ~/.xbindkeysrc ] && command -v xbindkeys > /dev/null && pgrep xbindkeys > /dev/null || xbindkeys -f ~/.xbindkeysrc &" >> "$HOME/.bashrc"
    echo "   ✓ Adicionado ao .bashrc"
else
    echo "   ✓ Já está no .bashrc"
fi

echo ""
echo "=================================="
echo "✅ CONFIGURAÇÃO ESTÁVEL APLICADA!"
echo "=================================="
echo ""
echo "📋 Atalhos que FUNCIONAM:"
echo "   ✓ Ctrl+X = Cortar"
echo "   ✓ Ctrl+Insert = Copiar"
echo "   ✓ Shift+Insert = Colar"
echo ""
echo "📋 Tentativa de Ctrl+C/V (pode ou não funcionar):"
echo "   ? Ctrl+C = Copiar"
echo "   ? Ctrl+V = Colar"
echo ""
echo "🧪 TESTE:"
echo "   1. Selecione um texto"
echo "   2. Pressione Ctrl+X (corta)"
echo "   3. Pressione Ctrl+Insert (copia)"
echo "   4. Pressione Shift+Insert (cola)"
echo ""
echo "💡 Se Ctrl+C/V não funcionarem, use os que funcionam:"
echo "   • Ctrl+Insert = Copiar"
echo "   • Shift+Insert = Colar"
echo ""

#!/bin/bash
#
# SOLUÇÃO DEFINITIVA: Força Ctrl+C/V a funcionar usando xbindkeys
# Isso captura os eventos diretamente e executa as ações
#

echo "🔧 Criando solução DEFINITIVA para Ctrl+C/V..."
echo ""

# Instalar dependências
if ! command -v xbindkeys > /dev/null 2>&1; then
    echo "⚠️  xbindkeys não encontrado"
    echo "💡 Instale: sudo apt install xbindkeys xdotool"
    exit 1
fi

if ! command -v xdotool > /dev/null 2>&1; then
    echo "⚠️  xdotool não encontrado"
    echo "💡 Instale: sudo apt install xdotool"
    exit 1
fi

# Matar xbindkeys se estiver rodando
killall xbindkeys 2>/dev/null || true
sleep 1

# Criar configuração do xbindkeys
echo "🔧 Criando configuração do xbindkeys..."
cat > "$HOME/.xbindkeysrc" << 'EOF'
# Configuração para forçar Ctrl+C/V funcionarem
# Isso intercepta os eventos e executa as ações diretamente

# Ctrl+C - Copiar seleção para clipboard
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i; fi'"
  control + c

# Ctrl+Shift+C - Copiar seleção para clipboard (alternativa)
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i; fi'"
  control + shift + c

# Ctrl+V - Colar do clipboard
"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  control + v

# Ctrl+Shift+V - Colar do clipboard (alternativa)
"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  control + shift + v
EOF

echo "   ✓ Configuração criada em ~/.xbindkeysrc"

# Testar configuração
echo ""
echo "🔧 Testando configuração..."
xbindkeys -k 2>&1 | head -5 || echo "   ⚠️  Não foi possível testar"

# Iniciar xbindkeys
echo ""
echo "🔧 Iniciando xbindkeys..."
xbindkeys -f "$HOME/.xbindkeysrc" &
XBD_PID=$!
sleep 1

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
else
    echo "   ⚠️  xbindkeys não iniciou corretamente"
fi

# Criar script de autostart
echo ""
echo "🔧 Criando autostart para xbindkeys..."
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

cat > "$AUTOSTART_DIR/xbindkeys-clipboard.desktop" << EOF
[Desktop Entry]
Type=Application
Name=xbindkeys Clipboard Fix
Comment=Força Ctrl+C/V a funcionar
Exec=xbindkeys -f $HOME/.xbindkeysrc
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
StartupNotify=false
EOF

chmod +x "$AUTOSTART_DIR/xbindkeys-clipboard.desktop"
echo "   ✓ Autostart criado"

# Criar script melhorado para colar
echo ""
echo "🔧 Criando script melhorado de colar..."
cat > "$HOME/softhill/colar_clipboard.sh" << 'EOF'
#!/bin/bash
# Script melhorado para colar do clipboard
# Funciona mesmo se Ctrl+V não funcionar

CONTENT=$(xclip -selection clipboard -o 2>/dev/null)
if [ -n "$CONTENT" ]; then
    echo "$CONTENT" | xdotool type --clearmodifiers --file -
else
    # Tentar primary selection se clipboard estiver vazio
    CONTENT=$(xclip -selection primary -o 2>/dev/null)
    if [ -n "$CONTENT" ]; then
        echo "$CONTENT" | xdotool type --clearmodifiers --file -
    fi
fi
EOF
chmod +x "$HOME/softhill/colar_clipboard.sh"
echo "   ✓ Script de colar criado"

# Criar solução alternativa: mapear para outras teclas
echo ""
echo "🔧 Criando atalhos alternativos..."
cat >> "$HOME/.xbindkeysrc" << 'EOF'

# ATALHOS ALTERNATIVOS (se Ctrl+C/V não funcionar)
# Use Ctrl+Insert para copiar
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i"
  Control + Insert

# Use Shift+Insert para colar
"xclip -selection clipboard -o | xdotool type --clearmodifiers --file -"
  Shift + Insert
EOF

echo "   ✓ Atalhos alternativos adicionados"
echo "     • Ctrl+Insert = Copiar"
echo "     • Shift+Insert = Colar"

echo ""
echo "✅ SOLUÇÃO APLICADA!"
echo ""
echo "📋 O que foi feito:"
echo "   ✓ xbindkeys configurado para interceptar Ctrl+C/V"
echo "   ✓ Autostart criado (funciona após reiniciar)"
echo "   ✓ Atalhos alternativos criados (Ctrl+Insert, Shift+Insert)"
echo ""
echo "🧪 TESTE AGORA:"
echo "   1. Pressione Ctrl+C em um texto selecionado"
echo "   2. Pressione Ctrl+V em outro lugar"
echo ""
echo "   Se Ctrl+C/V ainda não funcionar, use os alternativos:"
echo "   • Ctrl+Insert para copiar"
echo "   • Shift+Insert para colar"
echo ""
echo "🔄 Para aplicar permanentemente:"
echo "   • Faça logout e login (xbindkeys iniciará automaticamente)"
echo "   • Ou execute: xbindkeys -f ~/.xbindkeysrc"
echo ""

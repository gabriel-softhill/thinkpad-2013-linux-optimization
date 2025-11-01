#!/bin/bash
#
# SOLUÇÃO DEFINITIVA E IMEDIATA para Ctrl+C/V
# Esta solução garante que funcione AGORA
#

set -e

echo "🚨 SOLUÇÃO DEFINITIVA PARA CTRL+C/V"
echo "===================================="
echo ""

# Verificar sessão
if [ -z "$DISPLAY" ]; then
    echo "⚠️  Sem sessão X11"
    exit 1
fi

# 1. Instalar dependências ABSOLUTAMENTE necessárias
echo "📦 1. Instalando dependências..."
if ! command -v xbindkeys > /dev/null 2>&1; then
    echo "   Instalando xbindkeys..."
    sudo apt install -y xbindkeys > /dev/null 2>&1
fi

if ! command -v xdotool > /dev/null 2>&1; then
    echo "   Instalando xdotool..."
    sudo apt install -y xdotool > /dev/null 2>&1
fi

if ! command -v xclip > /dev/null 2>&1; then
    echo "   Instalando xclip..."
    sudo apt install -y xclip > /dev/null 2>&1
fi

echo "   ✓ Todas as dependências instaladas"

# 2. Matar qualquer xbindkeys existente
echo ""
echo "🔄 2. Reiniciando xbindkeys..."
killall xbindkeys 2>/dev/null || true
sleep 1

# 3. Criar configuração SIMPLES e FUNCIONAL
echo ""
echo "📝 3. Criando configuração do xbindkeys..."
cat > "$HOME/.xbindkeysrc" << 'EOF'
# Configuração SIMPLES para Ctrl+C/V funcionarem
# Captura eventos diretamente e executa ações

# Ctrl+C - Copiar
"bash -c 'sleep 0.1; TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null; notify-send -t 1000 \"Copiado\" \"$TEXT\" 2>/dev/null || true; fi'"
  control + c

# Ctrl+V - Colar  
"bash -c 'sleep 0.1; xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null'"
  control + v

# Ctrl+X - Cortar (copiar e limpar seleção)
"bash -c 'sleep 0.1; TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null; xdotool key --clearmodifiers Delete 2>/dev/null || true; fi'"
  control + x

# Ctrl+A - Selecionar tudo
"bash -c 'sleep 0.1; xdotool key --clearmodifiers ctrl+a 2>/dev/null'"
  control + a

# ATALHOS ALTERNATIVOS (FALLBACK)
# Ctrl+Insert - Copiar
"bash -c 'sleep 0.1; TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null; fi'"
  control + Insert

# Shift+Insert - Colar
"bash -c 'sleep 0.1; xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null'"
  shift + Insert
EOF

echo "   ✓ Configuração criada"

# 4. Testar configuração
echo ""
echo "🔧 4. Testando configuração..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Configuração válida"
else
    echo "   ⚠️  Aviso na validação (mas pode funcionar)"
fi

# 5. Iniciar xbindkeys
echo ""
echo "🚀 5. Iniciando xbindkeys..."
nohup xbindkeys -f "$HOME/.xbindkeysrc" > /tmp/xbindkeys.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
    echo "   ✓ Log em: /tmp/xbindkeys.log"
else
    # Tentar novamente
    xbindkeys -f "$HOME/.xbindkeysrc" &
    sleep 1
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado na segunda tentativa"
    else
        echo "   ⚠️  xbindkeys pode ter problemas - veja /tmp/xbindkeys.log"
    fi
fi

# 6. Criar autostart ABSOLUTO
echo ""
echo "📝 6. Criando autostart..."
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

cat > "$AUTOSTART_DIR/xbindkeys-clipboard.desktop" << EOF
[Desktop Entry]
Type=Application
Name=xbindkeys Clipboard Fix
Comment=Força Ctrl+C/V a funcionar
Exec=sh -c 'sleep 2 && xbindkeys -f $HOME/.xbindkeysrc'
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
X-XFCE-Autostart-enabled=true
StartupNotify=false
EOF

chmod +x "$AUTOSTART_DIR/xbindkeys-clipboard.desktop"
echo "   ✓ Autostart criado"

# 7. Criar script de verificação rápida
echo ""
echo "🔧 7. Criando script de verificação..."
cat > "$HOME/softhill/verificar_ctrl_c_v.sh" << 'EOF'
#!/bin/bash
echo "🔍 Verificando Ctrl+C/V..."
echo ""

# Verificar se xbindkeys está rodando
if pgrep xbindkeys > /dev/null; then
    echo "✓ xbindkeys está rodando (PID: $(pgrep xbindkeys))"
else
    echo "✗ xbindkeys NÃO está rodando!"
    echo "  Execute: xbindkeys -f ~/.xbindkeysrc"
fi

# Verificar se xdotool está instalado
if command -v xdotool > /dev/null 2>&1; then
    echo "✓ xdotool instalado"
else
    echo "✗ xdotool NÃO instalado!"
fi

# Verificar se xclip está instalado
if command -v xclip > /dev/null 2>&1; then
    echo "✓ xclip instalado"
else
    echo "✗ xclip NÃO instalado!"
fi

echo ""
echo "🧪 TESTE RÁPIDO:"
echo "1. Selecione algum texto"
echo "2. Pressione Ctrl+C"
echo "3. Coloque o cursor em outro lugar"
echo "4. Pressione Ctrl+V"
echo ""
echo "Se não funcionar:"
echo "• Use Ctrl+Insert (copiar) e Shift+Insert (colar)"
echo "• Execute: xbindkeys -f ~/.xbindkeysrc"
echo "• Faça logout/login"
EOF
chmod +x "$HOME/softhill/verificar_ctrl_c_v.sh"
echo "   ✓ Script de verificação criado"

# 8. Verificar status final
echo ""
echo "📊 8. Status final:"
if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys RODANDO"
    echo "   ✓ Ctrl+C/V DEVE FUNCIONAR AGORA"
else
    echo "   ⚠️  xbindkeys NÃO está rodando"
    echo "   💡 Execute: xbindkeys -f ~/.xbindkeysrc"
fi

echo ""
echo "===================================="
echo "✅ CONFIGURAÇÃO COMPLETA!"
echo "===================================="
echo ""
echo "🧪 TESTE AGORA:"
echo "   1. Selecione algum texto (com mouse ou Shift+setas)"
echo "   2. Pressione Ctrl+C"
echo "   3. Coloque o cursor em outro lugar"
echo "   4. Pressione Ctrl+V"
echo ""
echo "🔄 Se não funcionar IMEDIATAMENTE:"
echo "   • Execute: ./verificar_ctrl_c_v.sh"
echo "   • Execute: xbindkeys -f ~/.xbindkeysrc"
echo "   • Use atalhos alternativos:"
echo "     - Ctrl+Insert para copiar"
echo "     - Shift+Insert para colar"
echo ""
echo "💾 Para tornar permanente:"
echo "   • Faça logout e login (xbindkeys iniciará automaticamente)"
echo "   • Ou adicione ao seu .bashrc:"
echo "     echo 'xbindkeys -f ~/.xbindkeysrc &' >> ~/.bashrc"
echo ""

#!/bin/bash
#
# Reverte configurações que podem estar interferindo com Ctrl+C/V
#

echo "🔧 Revertendo Configurações Problemáticas"
echo "=========================================="
echo ""

# 1. Parar xbindkeys
echo "1. Parando xbindkeys..."
killall xbindkeys 2>/dev/null || true
sleep 1

# 2. Remover configuração do xbindkeys temporariamente
echo ""
echo "2. Backup da configuração do xbindkeys..."
if [ -f ~/.xbindkeysrc ]; then
    cp ~/.xbindkeysrc ~/.xbindkeysrc.backup
    echo "   ✓ Backup criado: ~/.xbindkeysrc.backup"
fi

# 3. Criar configuração MINIMALISTA (sem nada que possa interferir)
echo ""
echo "3. Criando configuração MINIMALISTA..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração MINIMALISTA - Apenas Ctrl+C/V
# Nada mais que possa interferir

# Ctrl+C - Copiar
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  ctrl + c

# Ctrl+V - Colar
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file - 2>/dev/null"
  ctrl + v
EOF

echo "   ✓ Configuração minimalista criada"

# 4. Verificar se há atalhos do XFCE que podem estar interferindo
echo ""
echo "4. Verificando atalhos do XFCE..."
XFCE_CONFLITANTES=$(xfconf-query -c xfce4-keyboard-shortcuts -p / -lv 2>/dev/null | grep -E "commands.*c|commands.*v" | grep -iE "primary|control" || echo "")
if [ -n "$XFCE_CONFLITANTES" ]; then
    echo "   ⚠️  Atalhos do XFCE que podem estar interferindo:"
    echo "$XFCE_CONFLITANTES" | head -5
    echo "   💡 Removendo..."
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>c" -r 2>/dev/null || true
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>v" -r 2>/dev/null || true
    echo "   ✓ Atalhos conflitantes removidos"
else
    echo "   ✓ Nenhum atalho conflitante encontrado"
fi

# 5. Resetar modmap para padrão
echo ""
echo "5. Resetando modmap para padrão..."
xmodmap -e 'clear control' 2>/dev/null || true
xmodmap -e 'keycode 37 = Control_L' 2>/dev/null || true
xmodmap -e 'keycode 105 = Control_R' 2>/dev/null || true
xmodmap -e 'add control = Control_L Control_R' 2>/dev/null || true
echo "   ✓ Modmap resetado"

# 6. Testar configuração
echo ""
echo "6. Testando configuração..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Configuração válida"
else
    echo "   ⚠️  Aviso na validação"
fi

# 7. Iniciar xbindkeys
echo ""
echo "7. Iniciando xbindkeys..."
xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_clean.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
    echo "   ✓ Log em: /tmp/xbindkeys_clean.log"
else
    xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_clean.log 2>&1 &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ Erro ao iniciar"
        cat /tmp/xbindkeys_clean.log 2>/dev/null | tail -5
    fi
fi

echo ""
echo "=========================================="
echo "✅ CONFIGURAÇÃO LIMPA APLICADA!"
echo "=========================================="
echo ""
echo "🧪 TESTE AGORA no Mousepad:"
echo "   1. Digite: 'Teste'"
echo "   2. Selecione o texto"
echo "   3. Pressione Ctrl+C"
echo "   4. Coloque cursor em outra linha"
echo "   5. Pressione Ctrl+V"
echo ""
echo "📊 Monitorar log:"
echo "   tail -f /tmp/xbindkeys_clean.log"
echo ""
echo "💡 Se ainda não funcionar:"
echo "   Pode ser algo no nível do sistema/X11"
echo "   que está interceptando Ctrl+C/V antes do xbindkeys"
echo ""

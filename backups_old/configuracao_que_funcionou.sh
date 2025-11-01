#!/bin/bash
#
# CONFIGURAÇÃO QUE FUNCIONOU
# Baseada exatamente nos momentos que o usuário disse "funcionando"
#

echo "✅ CONFIGURAÇÃO QUE FUNCIONOU"
echo "=============================="
echo ""

# Parar tudo primeiro
echo "1. Parando processos..."
killall xbindkeys 2>/dev/null || true
sleep 2

# Verificar se não há processos duplicados
XBD_COUNT=$(pgrep xbindkeys | wc -l)
if [ "$XBD_COUNT" -gt 0 ]; then
    echo "   ⚠️  Ainda há $XBD_COUNT processo(s) - limpando..."
    killall -9 xbindkeys 2>/dev/null || true
    sleep 2
fi

# Criar configuração EXATAMENTE como funcionou
echo ""
echo "2. Criando configuração EXATA que funcionou..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração EXATA que funcionou quando o usuário disse "ctrl c e ctrl v funcionando"
# Baseada no CONFIGURACAO_FINAL.sh que funcionou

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

echo "   ✓ Configuração criada (baseada na que funcionou)"

# Iniciar xbindkeys
echo ""
echo "3. Iniciando xbindkeys..."
xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_funcionou.log 2>&1 &
sleep 4

# Verificar se iniciou corretamente
XBD_COUNT=$(pgrep xbindkeys | wc -l)
if [ "$XBD_COUNT" -eq 1 ]; then
    PID=$(pgrep xbindkeys)
    echo "   ✓ xbindkeys iniciado (PID: $PID)"
    echo "   ✓ Apenas 1 processo (sem conflitos)"
elif [ "$XBD_COUNT" -gt 1 ]; then
    echo "   ⚠️  Múltiplos processos detectados ($XBD_COUNT) - limpando..."
    killall xbindkeys 2>/dev/null || true
    sleep 2
    xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_funcionou.log 2>&1 &
    sleep 4
    if pgrep xbindkeys | wc -l -eq 1; then
        echo "   ✓ xbindkeys reiniciado corretamente"
    else
        echo "   ✗ Erro ao reiniciar"
        exit 1
    fi
else
    echo "   ✗ Erro ao iniciar xbindkeys"
    cat /tmp/xbindkeys_funcionou.log | tail -5
    exit 1
fi

echo ""
echo "=========================================="
echo "✅ CONFIGURAÇÃO APLICADA!"
echo "=========================================="
echo ""
echo "📋 Atalhos configurados (baseados no que funcionou):"
echo "   ✓ Ctrl+X = Cortar"
echo "   ✓ Ctrl+C = Copiar"
echo "   ✓ Ctrl+V = Colar"
echo "   ✓ Ctrl+Insert = Copiar (alternativa)"
echo "   ✓ Shift+Insert = Colar (alternativa)"
echo ""
echo "🧪 TESTE AGORA:"
echo "   Teste Ctrl+X, Ctrl+C, Ctrl+V várias vezes"
echo "   Esta é a configuração EXATA que funcionou antes"
echo ""

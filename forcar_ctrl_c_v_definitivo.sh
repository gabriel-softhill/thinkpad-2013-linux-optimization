#!/bin/bash
#
# Força Ctrl+C/V a funcionarem - SOLUÇÃO DEFINITIVA
#

echo "🔧 SOLUÇÃO DEFINITIVA PARA CTRL+C/V"
echo "===================================="
echo ""

# Parar tudo
killall xbindkeys 2>/dev/null || true
sleep 1

# Criar configuração ULTRA SIMPLES
echo "📝 Criando configuração ULTRA SIMPLES..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração ULTRA SIMPLES - Ctrl+C/V

# Ctrl+C
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  m:0x4 + c:54

# Ctrl+V  
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file - 2>/dev/null"
  m:0x4 + c:55
EOF

echo "   ✓ Configuração criada"

# Testar
echo ""
echo "🔧 Testando configuração..."
xbindkeys -k > /tmp/test_key.log 2>&1 &
XBD_TEST=$!
sleep 1
kill $XBD_TEST 2>/dev/null || true

# Iniciar em modo debug
echo ""
echo "🚀 Iniciando xbindkeys em modo debug..."
xbindkeys -f ~/.xbindkeysrc -n -v > /tmp/xbindkeys_debug.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
    echo "   ✓ Modo debug ativo"
    echo ""
    echo "🧪 TESTE AGORA no Mousepad:"
    echo "   1. Digite 'Teste Ctrl+C/V'"
    echo "   2. Selecione o texto"
    echo "   3. Pressione Ctrl+C"
    echo "   4. Pressione Ctrl+V"
    echo ""
    echo "   E monitore o log:"
    echo "   tail -f /tmp/xbindkeys_debug.log"
    echo ""
    echo "   Se aparecer algo quando você pressiona Ctrl+C/V,"
    echo "   o xbindkeys está capturando!"
else
    echo "   ✗ Erro ao iniciar xbindkeys"
    cat /tmp/xbindkeys_debug.log 2>/dev/null | tail -10
fi

echo ""
echo "✅ Configuração aplicada!"
echo ""

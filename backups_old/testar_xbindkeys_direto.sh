#!/bin/bash
#
# Teste DIRETO do xbindkeys para ver se está capturando eventos
#

echo "🔍 Teste DIRETO do xbindkeys"
echo "============================="
echo ""

# Parar xbindkeys
echo "1. Parando xbindkeys..."
killall xbindkeys 2>/dev/null || true
sleep 1

# Criar configuração de teste SIMPLES
echo ""
echo "2. Criando configuração de teste..."
cat > /tmp/xbindkeys_test.rc << 'EOF'
# Teste simples
"notify-send 'TESTE' 'Ctrl+C foi pressionado!' 2>/dev/null || echo 'Ctrl+C capturado!'"
  control + c

"notify-send 'TESTE' 'Ctrl+V foi pressionado!' 2>/dev/null || echo 'Ctrl+V capturado!'"
  control + v
EOF

# Iniciar xbindkeys com log detalhado
echo ""
echo "3. Iniciando xbindkeys em modo de teste..."
echo "   Uma janela será aberta, pressione Ctrl+C e Ctrl+V para testar"
echo ""
xbindkeys -f /tmp/xbindkeys_test.rc -v -n > /tmp/xbindkeys_debug.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "✓ xbindkeys iniciado (PID: $XBD_PID)"
    echo ""
    echo "🧪 TESTE AGORA:"
    echo "   Pressione Ctrl+C e Ctrl+V"
    echo "   Você deve ver notificações ou mensagens"
    echo ""
    echo "   Pressione Enter aqui quando terminar o teste..."
    read
    
    # Verificar log
    echo ""
    echo "📋 Log do xbindkeys:"
    cat /tmp/xbindkeys_debug.log | tail -20
    
    kill $XBD_PID 2>/dev/null || true
else
    echo "✗ xbindkeys não iniciou"
    echo "   Log:"
    cat /tmp/xbindkeys_debug.log
fi

echo ""
echo "4. Restaurando configuração original..."
xbindkeys -f ~/.xbindkeysrc > /dev/null 2>&1 &
echo "   ✓ Configuração original restaurada"

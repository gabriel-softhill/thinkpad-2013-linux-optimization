#!/bin/bash
#
# Teste DIRETO de Ctrl+C/V no Mousepad
#

echo "🧪 Teste DIRETO de Ctrl+C/V"
echo "=========================="
echo ""
echo "1. Abra Mousepad: mousepad &"
echo "2. Digite: 'Teste Ctrl+C/V'"
echo "3. Selecione o texto"
echo "4. Pressione Ctrl+C"
echo "5. Coloque cursor em outra linha"
echo "6. Pressione Ctrl+V"
echo ""
echo "O log do xbindkeys está em: /tmp/xbindkeys_debug.log"
echo ""
echo "Monitore em tempo real:"
echo "tail -f /tmp/xbindkeys_debug.log"
echo ""
echo "Pressione Enter quando terminar de testar..."
read

echo ""
echo "Verificando log..."
if [ -f /tmp/xbindkeys_debug.log ]; then
    echo "Últimas linhas do log:"
    tail -20 /tmp/xbindkeys_debug.log | grep -E "Exec|Command|54|55|c|v" || tail -10 /tmp/xbindkeys_debug.log
else
    echo "Log não encontrado"
fi
echo ""

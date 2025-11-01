#!/bin/bash
#
# Restaura a configuração que estava funcionando
# Usa git para reverter ao estado funcional
#

cd ~/softhill

echo "🔄 RESTAURANDO CONFIGURAÇÃO"
echo "=========================="
echo ""

# Verificar se existe versão funcional
if [ ! -f ./xbindkeysrc.funcionando ]; then
    echo "❌ Nenhuma versão funcional encontrada"
    echo "   Execute: ./versionar_configuracao.sh quando estiver funcionando"
    exit 1
fi

# Parar xbindkeys atual
echo "1. Parando xbindkeys atual..."
killall xbindkeys 2>/dev/null || true
sleep 2

# Restaurar configuração
echo "2. Restaurando configuração funcional..."
cp ./xbindkeysrc.funcionando ~/.xbindkeysrc
echo "   ✓ ~/.xbindkeysrc restaurado"

# Iniciar xbindkeys
echo "3. Iniciando xbindkeys..."
xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_restaurado.log 2>&1 &
sleep 3

if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys iniciado (PID: $(pgrep xbindkeys))"
    echo ""
    echo "✅ CONFIGURAÇÃO RESTAURADA!"
    echo ""
    echo "🧪 TESTE AGORA:"
    echo "   Ctrl+X, Ctrl+C, Ctrl+V devem funcionar"
else
    echo "   ✗ Erro ao iniciar xbindkeys"
    cat /tmp/xbindkeys_restaurado.log | tail -5
    exit 1
fi
echo ""

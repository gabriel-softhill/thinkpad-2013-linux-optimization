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

echo "✅ Configuração funcional encontrada:"
echo "   $(ls -lh xbindkeysrc.funcionando | awk '{print $5, $6, $7, $8, $9}')"

# Parar xbindkeys atual
echo ""
echo "1. Parando xbindkeys atual..."
killall xbindkeys 2>/dev/null || true
sleep 2

# Verificar se não há processos duplicados
XBD_COUNT=$(pgrep xbindkeys | wc -l)
if [ "$XBD_COUNT" -gt 0 ]; then
    echo "   ⚠️  Ainda há $XBD_COUNT processo(s) - limpando..."
    killall -9 xbindkeys 2>/dev/null || true
    sleep 2
fi

# Restaurar configuração
echo "2. Restaurando configuração funcional..."
cp ./xbindkeysrc.funcionando ~/.xbindkeysrc
echo "   ✓ ~/.xbindkeysrc restaurado (configuração que estava funcionando)"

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

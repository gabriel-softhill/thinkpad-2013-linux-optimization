#!/bin/bash
#
# Script rápido para recuperar Ctrl+Insert e Shift+Insert
# Use este script quando os atalhos pararem de funcionar
#

echo "🔧 Recuperando Atalhos (Ctrl+Insert e Shift+Insert)"
echo "===================================================="
echo ""

# Parar xbindkeys
echo "1. Parando xbindkeys..."
killall xbindkeys 2>/dev/null || true
sleep 1

# Recarregar configuração
echo "2. Recarregando configuração..."
if [ ! -f ~/.xbindkeysrc ]; then
    echo "   ⚠️  Configuração não encontrada!"
    echo "   💡 Execute: ./corrigir_clipboard_sincronizar.sh"
    exit 1
fi

# Iniciar xbindkeys
echo "3. Iniciando xbindkeys..."
xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_recover.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
else
    # Tentar novamente
    xbindkeys -f ~/.xbindkeysrc &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ Erro ao iniciar xbindkeys"
        echo "   💡 Veja o log: cat /tmp/xbindkeys_recover.log"
        exit 1
    fi
fi

# Verificar status
echo ""
echo "4. Verificando status..."
if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys está rodando"
    echo "   ✓ Atalhos devem estar funcionando"
    echo ""
    echo "🧪 TESTE:"
    echo "   1. Selecione um texto"
    echo "   2. Pressione Ctrl+Insert (copia)"
    echo "   3. Pressione Shift+Insert (cola)"
else
    echo "   ✗ xbindkeys não está rodando!"
fi

echo ""
echo "✅ Pronto! Atalhos recuperados."
echo ""

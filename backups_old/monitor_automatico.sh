#!/bin/bash
#
# Monitor automático que verifica e restaura xbindkeys se parar
# Executa em background continuamente
#

echo "🔄 Monitor Automático de xbindkeys"
echo "=================================="
echo ""

# Verificar se já está rodando
if pgrep -f "monitor_automatico.sh" > /dev/null; then
    echo "⚠️  Monitor já está rodando"
    exit 1
fi

echo "📝 Iniciando monitor automático..."
echo "   Este script verifica a cada 10 segundos se xbindkeys está rodando"
echo "   Se parar, reinicia automaticamente"
echo ""
echo "   Para parar: killall monitor_automatico.sh"
echo ""

# Loop de monitoramento
while true; do
    if ! pgrep xbindkeys > /dev/null; then
        echo "$(date '+%H:%M:%S') - ⚠️  xbindkeys parou! Reiniciando..."
        xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_auto_restart.log 2>&1 &
        sleep 2
        
        if pgrep xbindkeys > /dev/null; then
            echo "$(date '+%H:%M:%S') - ✅ xbindkeys reiniciado (PID: $(pgrep xbindkeys))"
        else
            echo "$(date '+%H:%M:%S') - ❌ Erro ao reiniciar xbindkeys"
        fi
    fi
    sleep 10
done

#!/bin/bash
# Monitor robusto que verifica mas não interfere se estiver funcionando

LAST_CHECK=0
RESTART_COUNT=0

while true; do
    XBD_COUNT=$(pgrep xbindkeys | wc -l)
    XBD_PID=$(pgrep xbindkeys | head -1)
    
    if [ "$XBD_COUNT" -eq 0 ]; then
        # Nenhum processo - reiniciar
        RESTART_COUNT=$((RESTART_COUNT + 1))
        echo "$(date '+%H:%M:%S') - ⚠️  xbindkeys parou (tentativa $RESTART_COUNT) - reiniciando..."
        xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_auto_restart.log 2>&1 &
        sleep 3
    elif [ "$XBD_COUNT" -gt 1 ]; then
        # Múltiplos processos - matar todos e reiniciar
        echo "$(date '+%H:%M:%S') - ⚠️  Múltiplos processos detectados ($XBD_COUNT) - limpando..."
        killall xbindkeys 2>/dev/null || true
        sleep 2
        xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_auto_restart.log 2>&1 &
        sleep 3
    fi
    
    # Aguardar antes de verificar novamente
    sleep 15
done

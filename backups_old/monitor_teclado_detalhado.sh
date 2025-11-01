#!/bin/bash
#
# Monitor detalhado de eventos de teclado
# Mostra informações completas sobre cada tecla pressionada
#

echo "🎹 Monitor Detalhado de Teclado"
echo "================================"
echo ""
echo "Este script captura eventos de teclado com informações detalhadas"
echo ""
echo "INSTRUÇÕES:"
echo "  • Uma janela xev será aberta"
echo "  • Clique na janela xev"
echo "  • Pressione Ctrl+C e Ctrl+V várias vezes"
echo "  • Observe o que é capturado"
echo ""
echo "Pressione Enter para iniciar..."
read

echo ""
echo "🔍 Capturando eventos (pressione Ctrl+C aqui para parar)..."
echo ""

# Usar xev com filtro específico
xev -root -event keyboard 2>&1 | \
    awk '
    /KeyPress|KeyRelease/ {
        event_type = $1
        in_event = 1
        keycode = ""
        keysym = ""
        state = ""
        control = ""
    }
    /keycode/ && in_event {
        keycode = $0
        gsub(/^[[:space:]]+/, "", keycode)
    }
    /keysym/ && in_event {
        keysym = $0
        gsub(/^[[:space:]]+/, "", keysym)
    }
    /state/ && in_event {
        state = $0
        gsub(/^[[:space:]]+/, "", state)
        if (match(state, /0x[0-9a-f]+/)) {
            state_hex = substr(state, RSTART, RLENGTH)
            state_dec = strtonum("0x" substr(state_hex, 3))
            # Verificar se bit 2 está setado (Control)
            if (and(state_dec, 0x4)) {
                control = "CONTROL PRESSIONADO"
            } else {
                control = "sem Control"
            }
        }
    }
    /^---/ && in_event {
        # Evento completo capturado
        print "========================================"
        print "EVENTO: " event_type
        print "KEYCODE: " keycode
        print "KEYSYM: " keysym
        print "STATE: " state
        print "CONTROL: " control
        if (control ~ /CONTROL/ && (keysym ~ /c|C/ || keycode ~ /54/)) {
            print ">>> CTRL+C DETECTADO!"
        }
        if (control ~ /CONTROL/ && (keysym ~ /v|V/ || keycode ~ /55/)) {
            print ">>> CTRL+V DETECTADO!"
        }
        if (control ~ /sem Control/ && (keysym ~ /c|C/ || keysym ~ /v|V/)) {
            print ">>> ATENÇÃO: C/V SEM CONTROL (modificador removido!)"
        }
        print "========================================"
        print ""
        in_event = 0
    }
    '

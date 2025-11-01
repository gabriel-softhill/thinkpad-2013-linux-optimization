#!/bin/bash
#
# Teste específico de Ctrl+C/V com captura de eventos
#

echo "🧪 Teste Específico de Ctrl+C/V"
echo "================================"
echo ""
echo "Este teste vai capturar especificamente Ctrl+C e Ctrl+V"
echo ""
echo "Pressione Enter para começar..."
read

echo ""
echo "🔍 Iniciando captura (pressione Ctrl+C aqui para parar)..."
echo ""

# Capturar eventos e filtrar apenas Ctrl+C/V
xev -root -event keyboard 2>&1 | \
    grep -A 10 -E "KeyPress|KeyRelease" | \
    grep -B 5 -A 5 -E "keycode.*54|keycode.*55|keysym.*c|keysym.*v|keysym.*C|keysym.*V|Control" | \
    awk '
    BEGIN {
        print "========================================"
        print "CAPTURANDO EVENTOS DE CTRL+C/V"
        print "========================================\n"
    }
    /KeyPress/ || /KeyRelease/ {
        event_type = $1
        print "\n>>> EVENTO: " event_type
    }
    /keycode.*54/ {
        print "   KEYCODE 54 (C) detectado"
    }
    /keycode.*55/ {
        print "   KEYCODE 55 (V) detectado"
    }
    /keysym.*0x63|c\)|c,/ {
        print "   KEYSYM: c (letra c)"
    }
    /keysym.*0x76|v\)|v,/ {
        print "   KEYSYM: v (letra v)"
    }
    /state.*0x[0-9a-f]+/ {
        match($0, /0x[0-9a-f]+/)
        state = substr($0, RSTART, RLENGTH)
        print "   STATE: " state
    }
    /Control/ || /state.*0x[4-9c-f]/ {
        if ($0 ~ /Control/ || $0 ~ /0x[4-9c-f]/) {
            print "   ✓ CONTROL DETECTADO"
        } else {
            print "   ✗ CONTROL NÃO DETECTADO"
        }
    }
    /^---/ {
        print "   ---"
    }
    '

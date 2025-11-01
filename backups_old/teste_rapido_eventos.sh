#!/bin/bash
#
# Teste RÁPIDO - mostra se eventos são capturados
#

echo "⚡ Teste RÁPIDO de Eventos"
echo "=========================="
echo ""
echo "Este script mostra rapidamente se Ctrl+C/V geram eventos"
echo ""

# Verificar se xev está disponível
if ! command -v xev > /dev/null 2>&1; then
    echo "⚠️  xev não encontrado. Instale: sudo apt install x11-utils"
    exit 1
fi

echo "Iniciando xev (janela será aberta)..."
echo ""
echo "1. Clique na janela xev"
echo "2. Pressione Ctrl+C"
echo "3. Pressione Ctrl+V"
echo "4. Observe os eventos abaixo"
echo ""
echo "Pressione Ctrl+C neste terminal para parar..."
echo ""

# Capturar e mostrar de forma simplificada
xev -root -event keyboard 2>&1 | \
    grep -E "KeyPress|keycode|keysym|state" | \
    awk '
    /KeyPress/ {
        print "\n--- NOVA TECLA PRESSIONADA ---"
    }
    /keycode/ {
        match($0, /keycode [0-9]+/)
        keycode = substr($0, RSTART, RLENGTH)
        print "  " keycode
    }
    /keysym/ {
        match($0, /0x[0-9a-f]+, [^,)]+/)
        keysym = substr($0, RSTART, RLENGTH)
        print "  Keysym: " keysym
    }
    /state/ {
        if (match($0, /0x[0-9a-f]+/)) {
            state = substr($0, RSTART, RLENGTH)
            state_dec = strtonum(state)
            if (and(state_dec, 0x4)) {
                print "  >>> CONTROL ESTÁ PRESSIONADO <<<"
            } else {
                print "  >>> CONTROL NÃO está pressionado <<<"
            }
        }
    }
    '

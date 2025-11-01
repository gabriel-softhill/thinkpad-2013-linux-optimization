#!/bin/bash
#
# Captura eventos de teclado em tempo real para diagnosticar
#

echo "🎹 Captura de Eventos de Teclado em Tempo Real"
echo "=============================================="
echo ""
echo "Este script vai mostrar TUDO que você pressionar no teclado"
echo ""
echo "INSTRUÇÕES:"
echo "  1. Uma janela xev será aberta"
echo "  2. Clique na janela xev para dar foco"
echo "  3. Pressione Ctrl+C e Ctrl+V"
echo "  4. Observe o que aparece abaixo"
echo ""
echo "Pressione Enter para começar..."
read

echo ""
echo "🔍 Iniciando captura de eventos..."
echo "   (Pressione Ctrl+C neste terminal para parar)"
echo ""

# Usar xev para capturar eventos
xev -root -event keyboard 2>&1 | while read line; do
    # Filtrar linhas relevantes
    if echo "$line" | grep -qE "keycode|keysym|state|KeyPress|KeyRelease|Control"; then
        # Destacar eventos importantes
        if echo "$line" | grep -qiE "control|c|v"; then
            echo -e "\033[1;33m>>> $line\033[0m"  # Amarelo para eventos importantes
        else
            echo "$line"
        fi
    fi
done

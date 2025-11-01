#!/bin/bash
echo "🧪 Teste Direto do Ctrl"
echo ""
echo "Este script vai abrir o xev para você testar Ctrl diretamente"
echo ""
echo "INSTRUÇÕES:"
echo "1. Uma janela xev será aberta"
echo "2. Clique na janela xev para dar foco"
echo "3. Pressione Ctrl"
echo "4. Pressione Ctrl+C (Ctrl seguido de C)"
echo "5. Observe os eventos na janela"
echo ""
echo "Se você VER eventos 'Control' e 'c', o sistema está funcionando."
echo "Se NÃO VER, há algo bloqueando no nível do sistema."
echo ""
read -p "Pressione Enter para abrir xev..."
xev -event keyboard | grep -E "state|keycode|keysym" &
XEV_PID=$!
sleep 1
echo ""
echo "xev aberto (PID: $XEV_PID)"
echo "Teste pressionar Ctrl e Ctrl+C na janela xev"
echo ""
echo "Pressione Ctrl+C aqui neste terminal para fechar o xev quando terminar"
read -p "Pressione Enter quando terminar..."
kill $XEV_PID 2>/dev/null || true

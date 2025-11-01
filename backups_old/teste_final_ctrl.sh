#!/bin/bash
#
# Teste FINAL e DIAGNÓSTICO COMPLETO
#

echo "🔍 DIAGNÓSTICO COMPLETO DE CTRL+C/V"
echo "===================================="
echo ""

# 1. Verificar xbindkeys
echo "1️⃣  Verificando xbindkeys..."
if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys está rodando"
    pgrep xbindkeys | while read pid; do
        echo "      PID: $pid"
    done
else
    echo "   ✗ xbindkeys NÃO está rodando!"
    echo "   💡 Iniciando..."
    xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys.log 2>&1 &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado"
    else
        echo "   ✗ Não foi possível iniciar xbindkeys"
        echo "   Log:"
        cat /tmp/xbindkeys.log 2>/dev/null || echo "   (sem log)"
    fi
fi

# 2. Verificar configuração
echo ""
echo "2️⃣  Verificando configuração..."
if [ -f ~/.xbindkeysrc ]; then
    echo "   ✓ Arquivo ~/.xbindkeysrc existe"
    
    CTRL_C=$(grep -c "control + c" ~/.xbindkeysrc || echo "0")
    CTRL_V=$(grep -c "control + v" ~/.xbindkeysrc || echo "0")
    
    if [ "$CTRL_C" -gt 0 ] && [ "$CTRL_V" -gt 0 ]; then
        echo "   ✓ Configuração de Ctrl+C/V encontrada"
    else
        echo "   ✗ Configuração incompleta!"
    fi
else
    echo "   ✗ Arquivo ~/.xbindkeysrc NÃO existe!"
fi

# 3. Testar se eventos estão sendo capturados
echo ""
echo "3️⃣  Testando captura de eventos..."
echo "   Pressione Ctrl+C AGORA (nesta janela ou em outro lugar)"
echo "   Aguarde 5 segundos..."
sleep 5

# Verificar log
if [ -f /tmp/xbindkeys.log ]; then
    RECENT=$(tail -20 /tmp/xbindkeys.log 2>/dev/null | grep -i "exec\|command" || echo "")
    if [ -n "$RECENT" ]; then
        echo "   ✓ Eventos sendo capturados"
        echo "   Log recente:"
        echo "$RECENT" | head -5
    else
        echo "   ⚠️  Nenhum evento capturado recentemente"
    fi
fi

# 4. Testar clipboard diretamente
echo ""
echo "4️⃣  Testando clipboard diretamente..."
echo "teste_direto_$(date +%s)" | xclip -selection clipboard -i 2>/dev/null && {
    CLIP=$(xclip -selection clipboard -o 2>/dev/null)
    if [ -n "$CLIP" ]; then
        echo "   ✓ Clipboard funciona corretamente"
        echo "   Conteúdo atual: $CLIP"
    else
        echo "   ✗ Clipboard não está funcionando"
    fi
} || echo "   ✗ Não foi possível testar clipboard"

# 5. Criar teste visual
echo ""
echo "5️⃣  Criando teste visual interativo..."
cat > /tmp/teste_ctrl.sh << 'EOF'
#!/bin/bash
# Teste visual do Ctrl+C
echo "Selecione este texto e pressione Ctrl+C"
echo "Depois coloque o cursor aqui e pressione Ctrl+V: "
read -r
echo ""
echo "Texto colado foi: $REPLY"
EOF
chmod +x /tmp/teste_ctrl.sh
echo "   ✓ Script de teste criado em /tmp/teste_ctrl.sh"

# 6. Solução alternativa imediata
echo ""
echo "6️⃣  Criando solução alternativa usando autokey ou atalhos diferentes..."
echo "   Atalhos que DEVE funcionar:"
echo "   • Ctrl+Insert para copiar"
echo "   • Shift+Insert para colar"
echo ""

# 7. Recomendação final
echo ""
echo "===================================="
echo "💡 RECOMENDAÇÕES:"
echo "===================================="
echo ""
echo "TESTE AGORA:"
echo "  1. Abra Mousepad: mousepad &"
echo "  2. Digite: 'Teste Ctrl+C/V'"
echo "  3. Selecione o texto"
echo "  4. Pressione Ctrl+C"
echo "  5. Coloque cursor em outro lugar"
echo "  6. Pressione Ctrl+V"
echo ""
echo "Se Ctrl+C/V não funcionar, use:"
echo "  • Ctrl+Insert = Copiar"
echo "  • Shift+Insert = Colar"
echo ""
echo "SE NADA FUNCIONAR:"
echo "  • Execute: killall xbindkeys && xbindkeys -f ~/.xbindkeysrc -v &"
echo "  • Veja o log: tail -f /tmp/xbindkeys.log"
echo "  • Teste em modo verbose para ver o que acontece"
echo ""

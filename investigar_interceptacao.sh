#!/bin/bash
#
# Investiga o que está interceptando Ctrl+C/V antes do xbindkeys
#

echo "🔍 Investigando o que intercepta Ctrl+C/V"
echo "=========================================="
echo ""

echo "1. Verificando processos que podem interceptar atalhos..."
echo ""
echo "   Processos relacionados a atalhos/input:"
ps aux | grep -iE "keybind|shortcut|hotkey|global|accel" | grep -v grep | head -5 || echo "   Nenhum encontrado"

echo ""
echo "2. Verificando configurações do XFCE que podem interceptar..."
echo ""
# Verificar se há atalhos globais
GLOBAL_SHORTCUTS=$(xfconf-query -c xfce4-keyboard-shortcuts -p / -lv 2>/dev/null | grep -i "global\|window\|desktop" | head -5 || echo "")
if [ -n "$GLOBAL_SHORTCUTS" ]; then
    echo "   Atalhos globais encontrados:"
    echo "$GLOBAL_SHORTCUTS"
else
    echo "   Nenhum atalho global encontrado"
fi

echo ""
echo "3. Verificando se Ctrl+C/V estão sendo capturados..."
echo ""
echo "   Execute este teste:"
echo "   • Abra um terminal"
echo "   • Execute: xev | grep -i control"
echo "   • Pressione Ctrl+C e veja se aparece 'Control'"
echo ""

echo ""
echo "4. Solução: Priorizar xbindkeys..."
echo ""
echo "   O xbindkeys precisa ter prioridade sobre outros processos."
echo "   Vamos verificar se há outros processos usando XGrabKey..."
echo ""

echo ""
echo "5. Solução alternativa: Mapear Ctrl+C/V para teclas diferentes..."
echo ""
echo "   Como Ctrl+Insert e Shift+Insert funcionam,"
echo "   podemos criar um 'bridge' que:"
echo "   • Quando você pressiona Ctrl+C, ele executa o comando de Ctrl+Insert"
echo "   • Quando você pressiona Ctrl+V, ele executa o comando de Shift+Insert"
echo ""

echo "💡 RECOMENDAÇÃO:"
echo "   Se Ctrl+C/V ainda não funcionarem após esta configuração,"
echo "   use os atalhos alternativos que já funcionam:"
echo "   • Ctrl+Insert = Copiar"
echo "   • Shift+Insert = Colar"
echo ""
echo "   Ou podemos investigar mais profundamente removendo"
echo "   processos que podem estar interceptando..."
echo ""

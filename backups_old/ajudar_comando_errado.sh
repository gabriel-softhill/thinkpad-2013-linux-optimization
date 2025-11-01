#!/bin/bash
#
# Ajuda quando comando foi executado errado
#

echo "🔧 Ajuda: Comando Executado Errado"
echo "==================================="
echo ""
echo "Vamos verificar e corrigir o que aconteceu..."
echo ""

# Verificar status atual
echo "1️⃣  Verificando status atual..."
echo ""

echo "xbindkeys:"
if pgrep xbindkeys > /dev/null; then
    echo "   ✓ Rodando (PID: $(pgrep xbindkeys | head -1))"
else
    echo "   ✗ NÃO está rodando"
    echo "   💡 Execute: xbindkeys -f ~/.xbindkeysrc &"
fi

echo ""
echo "Configuração:"
if [ -f ~/.xbindkeysrc ]; then
    echo "   ✓ Arquivo ~/.xbindkeysrc existe"
    LINES=$(wc -l < ~/.xbindkeysrc)
    echo "   ✓ Tamanho: $LINES linhas"
else
    echo "   ✗ Arquivo ~/.xbindkeysrc NÃO existe"
    echo "   💡 Execute: ./corrigir_clipboard_sincronizar.sh"
fi

echo ""
echo "2️⃣  Opções para corrigir:"
echo ""
echo "   A) Se o xbindkeys não está rodando:"
echo "      ./corrigir_clipboard_sincronizar.sh"
echo ""
echo "   B) Se você quer resetar tudo:"
echo "      killall xbindkeys"
echo "      ./corrigir_clipboard_sincronizar.sh"
echo ""
echo "   C) Se quer ver o que está configurado:"
echo "      cat ~/.xbindkeysrc"
echo ""
echo "   D) Se quer testar o clipboard:"
echo "      ./ver_clipboard.sh"
echo ""
echo "3️⃣  Me diga:"
echo "   • Qual comando você executou?"
echo "   • O que aconteceu?"
echo "   • Qual erro apareceu (se houver)?"
echo ""

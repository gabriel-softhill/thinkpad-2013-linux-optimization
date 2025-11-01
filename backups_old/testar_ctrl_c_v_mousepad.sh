#!/bin/bash
#
# Teste específico de Ctrl+C/V no Mousepad
#

echo "🧪 Teste Específico de Ctrl+C/V no Mousepad"
echo "============================================"
echo ""
echo "Este teste verifica se Ctrl+C/V funciona em apps gráficos"
echo ""

# Verificar se Mousepad está instalado
if ! command -v mousepad > /dev/null 2>&1; then
    echo "⚠️  Mousepad não encontrado"
    echo "💡 Instalando..."
    sudo apt install -y mousepad > /dev/null 2>&1 || {
        echo "   ✗ Erro ao instalar"
        echo "   💡 Teste com outro editor: gedit, leafpad, etc."
        exit 1
    }
fi

echo "✅ Mousepad instalado"
echo ""

# Abrir Mousepad
echo "🚀 Abrindo Mousepad..."
mousepad /tmp/teste_ctrl_c_v.txt &
MOUSEPAD_PID=$!
sleep 2

echo ""
echo "🧪 TESTE PASSO A PASSO:"
echo ""
echo "1. No Mousepad, digite: 'Teste de Ctrl+C/V'"
echo ""
echo "2. Selecione o texto completo (arraste ou Shift+setas)"
echo ""
echo "3. Pressione Ctrl+C"
echo "   → Se funcionar, o texto será copiado"
echo "   → Se aparecer apenas 'c', Ctrl+C não está sendo capturado"
echo ""
echo "4. Coloque o cursor em outra linha"
echo ""
echo "5. Pressione Ctrl+V"
echo "   → Se funcionar, o texto será colado"
echo "   → Se aparecer apenas 'v', Ctrl+V não está sendo capturado"
echo ""
echo "═══════════════════════════════════════════"
echo ""
echo "📊 Verificando xbindkeys..."
if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys está rodando"
    echo ""
    echo "   Monitore o log enquanto testa:"
    echo "   tail -f /tmp/xbindkeys*.log"
    echo ""
    echo "   Pressione Ctrl+C aqui para parar o monitoramento..."
else
    echo "   ✗ xbindkeys NÃO está rodando!"
    echo "   💡 Execute: ./recuperar_atalhos.sh"
fi

echo ""
echo "💡 Se Ctrl+C/V não funcionarem no Mousepad:"
echo "   • Use Ctrl+Insert e Shift+Insert (funcionam)"
echo "   • Verifique o log do xbindkeys"
echo ""

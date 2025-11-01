#!/bin/bash
#
# Investiga por que Ctrl+C/V não funciona mas Ctrl+T funciona
#

echo "🔍 Investigando Ctrl+C/V Específico"
echo "==================================="
echo ""
echo "Se Ctrl+T funciona, Control está OK"
echo "Problema é específico de Ctrl+C/V"
echo ""

# 1. Verificar se Ctrl+C/V estão sendo usados por algo
echo "1️⃣  Verificando quem está usando Ctrl+C/V..."
echo ""

echo "   Atalhos do XFCE relacionados a C e V:"
xfconf-query -c xfce4-keyboard-shortcuts -p / -lv 2>/dev/null | \
    grep -iE "primary.*c|primary.*v|control.*c|control.*v" | \
    head -10 || echo "   Nenhum encontrado"

# 2. Verificar processos que podem interceptar
echo ""
echo "2️⃣  Processos que podem interceptar Ctrl+C/V..."
echo ""
echo "   Clipboard managers:"
ps aux | grep -iE "clipboard|parcellite|clipit|glipper" | grep -v grep || echo "   Nenhum encontrado"

echo ""
echo "   Keyboard managers:"
ps aux | grep -iE "xbindkeys|autokey|sxhkd" | grep -v grep || echo "   Nenhum encontrado"

# 3. Testar se Ctrl+C está sendo capturado como sinal
echo ""
echo "3️⃣  Testando se Ctrl+C está sendo tratado como sinal..."
echo ""
echo "   💡 Ctrl+C pode estar sendo tratado como SIGINT"
echo "   (sinal de interrupção no terminal)"
echo ""

# 4. Verificar configuração do terminal
echo "4️⃣  Configuração do Terminal..."
echo ""
if [ -n "$TERM" ]; then
    echo "   Terminal: $TERM"
    echo "   💡 Em terminais, Ctrl+C é SIGINT (mata processos)"
    echo "   💡 Por isso não funciona como 'copiar' no terminal"
fi

# 5. Criar teste específico
echo ""
echo "5️⃣  Teste Específico..."
echo ""
echo "   Execute em um EDITOR GRÁFICO (Mousepad, Gedit):"
echo "   1. Abra Mousepad: mousepad &"
echo "   2. Digite algum texto"
echo "   3. Selecione o texto"
echo "   4. Pressione Ctrl+C"
echo "   5. Coloque o cursor em outro lugar"
echo "   6. Pressione Ctrl+V"
echo ""
echo "   Se funcionar no Mousepad mas não no terminal = normal"
echo "   (Terminal usa Ctrl+C para interromper processos)"
echo ""

# 6. Verificar se xbindkeys está capturando
echo ""
echo "6️⃣  Verificando xbindkeys..."
echo ""
if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys está rodando (PID: $(pgrep xbindkeys | head -1))"
    echo ""
    echo "   Teste: Pressione Ctrl+C em Mousepad e veja:"
    echo "   tail -f /tmp/xbindkeys*.log"
    echo "   Veja se aparece algo quando você pressiona Ctrl+C"
else
    echo "   ✗ xbindkeys não está rodando"
    echo "   💡 Execute: ./recuperar_atalhos.sh"
fi

# 7. Solução alternativa: usar outros atalhos
echo ""
echo "7️⃣  SOLUÇÃO ALTERNATIVA:"
echo "------------------------"
echo ""
echo "   Como Ctrl+C/V podem estar sendo interceptados por"
echo "   outros processos (especialmente no terminal),"
echo "   use os atalhos que funcionam:"
echo ""
echo "   ✓ Ctrl+Insert = Copiar"
echo "   ✓ Shift+Insert = Colar"
echo ""
echo "   Estes funcionam porque:"
echo "   • Não são comumente usados por outros processos"
echo "   • São padrão em muitos sistemas Unix"
echo "   • Funcionam tanto no terminal quanto em apps gráficos"
echo ""

echo "===================================="
echo ""

#!/bin/bash
#
# Diagnóstico COMPLETO da configuração do teclado
# Verifica se há configurações problemáticas
#

echo "🔍 DIAGNÓSTICO COMPLETO DO TECLADO"
echo "===================================="
echo ""

# 1. Layout do teclado
echo "1️⃣  Layout do Teclado:"
echo "----------------------"
setxkbmap -query 2>/dev/null || echo "   ⚠️  Não foi possível verificar"
echo ""

# 2. Modmap
echo "2️⃣  Modmap (mapeamento de teclas):"
echo "-----------------------------------"
echo "Control:"
xmodmap -pm 2>/dev/null | grep -i control || echo "   ⚠️  Não encontrado"
echo ""

# 3. Códigos de tecla específicos
echo "3️⃣  Códigos de Tecla Importantes:"
echo "-----------------------------------"
echo "Ctrl Left:"
xmodmap -pke 2>/dev/null | grep "keycode.*37.*Control" || echo "   ⚠️  Não encontrado"
echo "Ctrl Right:"
xmodmap -pke 2>/dev/null | grep "keycode.*105.*Control" || echo "   ⚠️  Não encontrado"
echo "Insert:"
xmodmap -pke 2>/dev/null | grep -i insert | head -2 || echo "   ⚠️  Não encontrado"
echo ""

# 4. Verificar configurações problemáticas
echo "4️⃣  Verificando Configurações Problemáticas:"
echo "----------------------------------------------"

# Verificar sticky keys
STICKY=$(xset q 2>/dev/null | grep -i "sticky" || echo "")
if [ -n "$STICKY" ]; then
    echo "   ⚠️  Sticky Keys pode estar ativado:"
    echo "$STICKY" | head -3
else
    echo "   ✓ Sticky Keys não detectado"
fi

# Verificar repeat
echo ""
echo "   Repeat Key:"
xset q 2>/dev/null | grep -i "repeat" | head -3 || echo "   ⚠️  Não foi possível verificar"

# 5. Verificar arquivos de configuração
echo ""
echo "5️⃣  Arquivos de Configuração:"
echo "------------------------------"
if [ -f ~/.Xmodmap ]; then
    echo "   ⚠️  ~/.Xmodmap existe (pode estar sobrescrevendo configurações)"
    echo "   Conteúdo relevante:"
    grep -iE "control|insert" ~/.Xmodmap | head -5 || echo "   (nenhum encontrado)"
else
    echo "   ✓ ~/.Xmodmap não existe"
fi

if [ -f ~/.xprofile ]; then
    echo ""
    echo "   ⚠️  ~/.xprofile existe (pode ter configurações de teclado)"
    grep -iE "xmodmap|setxkbmap|keyboard" ~/.xprofile | head -5 || echo "   (nenhum encontrado)"
else
    echo "   ✓ ~/.xprofile não existe"
fi

if [ -f ~/.bashrc ]; then
    echo ""
    echo "   ⚠️  ~/.bashrc tem configurações de teclado:"
    grep -iE "xmodmap|setxkbmap|keyboard|stty" ~/.bashrc | head -5 || echo "   (nenhum encontrado)"
fi

# 6. Testar eventos diretamente
echo ""
echo "6️⃣  Teste de Eventos de Teclado:"
echo "----------------------------------"
echo "   Para testar, execute:"
echo "   xev -event keyboard | grep -E 'keycode|keysym|state|Control'"
echo ""
echo "   E pressione Ctrl+Insert e Shift+Insert"
echo ""

# 7. Recomendações
echo ""
echo "7️⃣  RECOMENDAÇÕES:"
echo "------------------"
echo ""
echo "Se encontrar problemas:"
echo ""
echo "A) Resetar modmap:"
echo "   xmodmap -e 'clear control'"
echo "   xmodmap -e 'keycode 37 = Control_L'"
echo "   xmodmap -e 'keycode 105 = Control_R'"
echo "   xmodmap -e 'add control = Control_L Control_R'"
echo ""
echo "B) Resetar layout do teclado:"
echo "   setxkbmap -layout br -option"
echo ""
echo "C) Remover configurações problemáticas:"
echo "   mv ~/.Xmodmap ~/.Xmodmap.backup"
echo ""
echo "===================================="
echo ""

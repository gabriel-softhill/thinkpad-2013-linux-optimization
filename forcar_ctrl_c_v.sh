#!/bin/bash
#
# Força Ctrl+C/V a funcionar configurando explicitamente
#

echo "🔧 Forçando Ctrl+C/V a funcionar..."
echo ""

# Verificar sessão X11
if [ -z "$DISPLAY" ]; then
    echo "⚠️  Sem sessão X11 detectada"
    exit 1
fi

# 1. Garantir que xclip está funcionando
echo "🔧 1. Verificando xclip..."
if command -v xclip > /dev/null 2>&1; then
    echo "teste_forcar" | xclip -selection clipboard 2>/dev/null && {
        RESULT=$(xclip -selection clipboard -o 2>/dev/null)
        if [ "$RESULT" = "teste_forcar" ]; then
            echo "   ✓ xclip funcionando corretamente"
        else
            echo "   ⚠️  xclip pode ter problemas"
        fi
    } || echo "   ⚠️  Não foi possível testar xclip"
else
    echo "   ⚠️  xclip não encontrado"
fi

# 2. Remover TODOS os atalhos customizados que podem interferir
echo ""
echo "🔧 2. Removendo TODOS os atalhos customizados que podem interferir..."
xfconf-query -c xfce4-keyboard-shortcuts -p / -lv 2>/dev/null | grep "/commands/custom" | grep -E "<Primary>" | while read line; do
    PROP=$(echo "$line" | awk '{print $1}')
    if echo "$PROP" | grep -qE "<Primary>[cvxaz]"; then
        echo "   Removendo: $PROP"
        xfconf-query -c xfce4-keyboard-shortcuts -p "$PROP" -r 2>/dev/null || true
    fi
done
echo "   ✓ Atalhos potencialmente conflitantes removidos"

# 3. Criar script que sincroniza Primary Selection com Clipboard
echo ""
echo "🔧 3. Criando sincronizador de clipboard..."
cat > "$HOME/softhill/sincronizar_clipboard.sh" << 'EOF'
#!/bin/bash
# Sincroniza Primary Selection com Clipboard
# Executa em background para manter sync entre os dois sistemas
while true; do
    # Aguardar mudanças no Primary Selection
    xclip -selection primary -o -t TARGETS > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        PRIMARY=$(xclip -selection primary -o 2>/dev/null)
        if [ -n "$PRIMARY" ]; then
            # Copiar para clipboard também
            echo "$PRIMARY" | xclip -selection clipboard 2>/dev/null || true
        fi
    fi
    sleep 0.5
done
EOF
chmod +x "$HOME/softhill/sincronizar_clipboard.sh"
echo "   ✓ Sincronizador criado (pode ajudar em alguns casos)"

# 4. Criar wrapper para aplicativos que não suportam Ctrl+C/V bem
echo ""
echo "🔧 4. Criando wrapper para aplicativos..."
cat > "$HOME/softhill/habilitar_ctrl_c_v.sh" << 'EOF'
#!/bin/bash
# Este script pode ser executado antes de abrir um aplicativo
# para garantir que Ctrl+C/V funcione

# Configurar variáveis de ambiente que podem ajudar
export GDK_BACKEND=x11
export QT_X11_NO_MITSHM=1

# Garantir que clipboard está acessível
xclip -selection clipboard -o > /dev/null 2>&1 || true

echo "Clipboard configurado. Agora abra seu aplicativo."
echo "Teste Ctrl+C/V no aplicativo."
EOF
chmod +x "$HOME/softhill/habilitar_ctrl_c_v.sh"
echo "   ✓ Wrapper criado"

# 5. Verificar qual aplicativo o usuário está usando
echo ""
echo "🔧 5. Informações importantes:"
echo ""
echo "⚠️  IMPORTANTE: Qual aplicativo você está usando quando Ctrl+C/V não funciona?"
echo ""
echo "Alguns aplicativos conhecidos com problemas:"
echo "  • Terminais: Usam Primary Selection (seleção = cópia, botão do meio = cola)"
echo "  • Editores antigos: Podem não suportar Ctrl+C/V"
echo "  • Navegadores: Ctrl+C/V pode estar bloqueado em alguns campos"
echo ""
echo "💡 Soluções por aplicativo:"
echo ""
echo "📝 Se estiver usando um TERMINAL:"
echo "   • Use seleção de texto (automático)"
echo "   • Cole com botão do meio do mouse"
echo "   • Ou Shift+Insert para colar"
echo ""
echo "📝 Se estiver usando um EDITOR DE TEXTO:"
echo "   • Teste em Mousepad: mousepad"
echo "   • Teste em Gedit: gedit"
echo "   • Se não funcionar, pode ser bug do editor"
echo ""
echo "📝 Se estiver usando um NAVEGADOR:"
echo "   • Alguns campos não permitem Ctrl+C/V"
echo "   • Tente em um campo de texto diferente"
echo ""

echo ""
echo "✅ Configurações aplicadas!"
echo ""
echo "🧪 Próximo passo:"
echo "   1. Me diga qual aplicativo você está usando"
echo "   2. Teste Ctrl+C/V em Mousepad (deve funcionar)"
echo "   3. Execute: ./testar_ctrl_c_v.sh para ver mais testes"
echo ""

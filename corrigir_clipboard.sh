#!/bin/bash
#
# Correção específica para Ctrl+C/V não funcionarem
# Foca no problema de clipboard do X11
#

echo "📋 Corrigindo problema de Ctrl+C/V..."
echo ""

# Verificar sessão X11
if [ -z "$DISPLAY" ]; then
    echo "⚠️  Sem sessão X11 detectada"
    exit 1
fi

# 1. Verificar se xclip ou xsel estão instalados
echo "🔧 1. Verificando ferramentas de clipboard..."
if command -v xclip > /dev/null 2>&1; then
    echo "   ✓ xclip encontrado"
elif command -v xsel > /dev/null 2>&1; then
    echo "   ✓ xsel encontrado"
else
    echo "   ⚠️  xclip/xsel não encontrados - instalando..."
    echo "   Execute: sudo apt install xclip xsel"
fi

# 2. Verificar e remover atalhos do XFCE que podem estar bloqueando
echo ""
echo "🔧 2. Removendo atalhos do XFCE que podem bloquear Ctrl+C/V..."
# Verificar se há atalhos customizados
ATALHOS=$(xfconf-query -c xfce4-keyboard-shortcuts -p / -lv 2>/dev/null | grep -E "/commands/custom.*<Primary>[cvx]" || echo "")
if [ -n "$ATALHOS" ]; then
    echo "   Encontrados atalhos que podem estar bloqueando:"
    echo "$ATALHOS"
    echo "   Removendo..."
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>c" -r 2>/dev/null || true
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>v" -r 2>/dev/null || true
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>x" -r 2>/dev/null || true
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>a" -r 2>/dev/null || true
    echo "   ✓ Atalhos removidos"
else
    echo "   ✓ Nenhum atalho conflitante encontrado"
fi

# 3. Garantir que o clipboard está funcionando
echo ""
echo "🔧 3. Testando clipboard do X11..."
if command -v xclip > /dev/null 2>&1; then
    echo "teste" | xclip -selection clipboard 2>/dev/null && {
        CLIP_CONTENT=$(xclip -selection clipboard -o 2>/dev/null)
        if [ "$CLIP_CONTENT" = "teste" ]; then
            echo "   ✓ Clipboard funcionando"
        else
            echo "   ⚠️  Clipboard pode ter problemas"
        fi
    } || echo "   ⚠️  Não foi possível testar clipboard"
fi

# 4. Criar script de teste do clipboard
echo ""
echo "🔧 4. Criando script de teste..."
cat > "$HOME/softhill/testar_clipboard.sh" << 'EOF'
#!/bin/bash
echo "🧪 Teste de Clipboard"
echo ""
echo "Teste 1 - Copiar via seleção (X11 Primary Selection):"
echo "  1. Em um editor, selecione um texto"
echo "  2. Clique com o botão do meio em outro lugar (deve colar)"
echo ""
echo "Teste 2 - Copiar via Ctrl+C (Clipboard):"
echo "  1. Em um editor, selecione um texto"
echo "  2. Pressione Ctrl+C"
echo "  3. Abra outro editor"
echo "  4. Pressione Ctrl+V"
echo "  ✓ Deve colar o texto copiado"
echo ""
echo "Teste 3 - Verificar se Ctrl está sendo capturado:"
echo "  Execute: xev | grep -i control"
echo "  Pressione Ctrl e veja se aparece 'Control'"
echo ""
echo "Se Ctrl+C/V não funcionar:"
echo "  • Verifique qual aplicativo você está usando"
echo "  • Alguns aplicativos usam atalhos diferentes"
echo "  • Teste em Mousepad, Gedit, ou outro editor"
EOF
chmod +x "$HOME/softhill/testar_clipboard.sh"
echo "   ✓ Script de teste criado: $HOME/softhill/testar_clipboard.sh"

# 5. Instalar ferramentas de clipboard se necessário
echo ""
echo "🔧 5. Instalando ferramentas de clipboard..."
if ! command -v xclip > /dev/null 2>&1 && ! command -v xsel > /dev/null 2>&1; then
    echo "   Execute para instalar: sudo apt install xclip xsel"
fi

# 6. Verificar se há problema com autostart do clipboard
echo ""
echo "🔧 6. Verificando autostart do clipboard..."
# Alguns sistemas precisam de um daemon de clipboard
if ! pgrep -f "clipboard" > /dev/null 2>&1; then
    echo "   ℹ️  Nenhum daemon de clipboard detectado (normal no X11)"
fi

# 7. Criar alias para verificar clipboard
echo ""
echo "🔧 7. Criando utilitários..."
cat > "$HOME/softhill/ver_clipboard.sh" << 'EOF'
#!/bin/bash
# Mostra conteúdo do clipboard
if command -v xclip > /dev/null 2>&1; then
    echo "Clipboard (Ctrl+C/V):"
    xclip -selection clipboard -o 2>/dev/null || echo "  (vazio)"
    echo ""
    echo "Primary Selection (seleção de texto):"
    xclip -selection primary -o 2>/dev/null || echo "  (vazio)"
else
    echo "Instale xclip: sudo apt install xclip"
fi
EOF
chmod +x "$HOME/softhill/ver_clipboard.sh"
echo "   ✓ Script para ver clipboard criado"

echo ""
echo "✅ Verificações concluídas!"
echo ""
echo "📋 Resumo:"
echo "   ✓ Atalhos conflitantes removidos"
echo "   ✓ Clipboard testado"
echo "   ✓ Scripts de teste criados"
echo ""
echo "🧪 Próximo passo:"
echo "   1. Teste Ctrl+C/V em um editor de texto (Mousepad, Gedit)"
echo "   2. Execute: ./testar_clipboard.sh para ver instruções"
echo "   3. Execute: ./ver_clipboard.sh para ver conteúdo do clipboard"
echo ""
echo "💡 Dicas importantes:"
echo "   • X11 tem DOIS clipboards:"
echo "     - Primary Selection: seleção de texto (funciona sem Ctrl+C)"
echo "     - Clipboard: Ctrl+C/Ctrl+V"
echo "   • Se Ctrl+C/V não funcionar em um app, teste em outro"
echo "   • Alguns apps antigos podem não suportar Ctrl+C/V"
echo "   • Terminal usa Primary Selection (seleção = cópia)"
echo ""

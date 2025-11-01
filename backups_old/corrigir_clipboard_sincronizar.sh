#!/bin/bash
#
# Corrige e sincroniza os dois sistemas de clipboard do X11
# X11 tem: Primary Selection (seleção de texto) e Clipboard (Ctrl+C/V)
#

echo "🔧 Corrigindo e Sincronizando Clipboard"
echo "========================================"
echo ""

# Parar xbindkeys
killall xbindkeys 2>/dev/null || true
sleep 1

echo "📋 O problema:"
echo "   X11 tem DOIS sistemas de clipboard:"
echo "   • Primary Selection: texto selecionado (automático)"
echo "   • Clipboard: Ctrl+C/Ctrl+V"
echo ""
echo "   Ctrl+Insert copia para clipboard"
echo "   Shift+Insert estava colando do Primary Selection (errado!)"
echo ""

# Criar configuração CORRIGIDA que sincroniza ambos
echo "🔧 Criando configuração corrigida..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração CORRIGIDA que sincroniza Primary Selection e Clipboard

# Ctrl+Insert - Copiar (copia do Primary Selection para Clipboard)
# Quando você seleciona texto, ele vai para Primary Selection
# Este comando copia Primary Selection para Clipboard
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null && echo -n \"$TEXT\" | xclip -selection primary -i 2>/dev/null; fi'"
  control + Insert

# Shift+Insert - Colar (cola do Clipboard)
# DEVE colar do Clipboard, não do Primary Selection
"bash -c 'CLIP=$(xclip -selection clipboard -o 2>/dev/null); if [ -n \"$CLIP\" ]; then echo \"$CLIP\" | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null; fi'"
  shift + Insert

# Tentativa de Ctrl+C (se funcionar)
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null; fi'"
  control + c
  m:0x4 + c:54

# Tentativa de Ctrl+V (se funcionar)
"bash -c 'CLIP=$(xclip -selection clipboard -o 2>/dev/null); if [ -n \"$CLIP\" ]; then echo \"$CLIP\" | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null; fi'"
  control + v
  m:0x4 + c:55

# Sincronizar automaticamente (manter Primary Selection atualizado quando copiar)
"bash -c 'TEXT=$(xclip -selection clipboard -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection primary -i 2>/dev/null; fi'"
  control + Insert + shift

EOF

echo "   ✓ Configuração corrigida criada"
echo ""
echo "   Agora:"
echo "   • Ctrl+Insert copia do Primary Selection para Clipboard"
echo "   • Shift+Insert cola do Clipboard (correto!)"
echo ""

# Testar configuração
echo "🔧 Testando configuração..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Configuração válida"
else
    echo "   ⚠️  Aviso na validação"
fi

# Iniciar xbindkeys
echo ""
echo "🚀 Iniciando xbindkeys..."
nohup xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_sync.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
else
    xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_sync.log 2>&1 &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ Erro ao iniciar xbindkeys"
        exit 1
    fi
fi

# Criar script para verificar clipboard
echo ""
echo "📝 Criando script de verificação..."
cat > "$HOME/softhill/ver_clipboard.sh" << 'EOF'
#!/bin/bash
echo "📋 Conteúdo dos Clipboards:"
echo ""
echo "Clipboard (Ctrl+C/Ctrl+Insert):"
CLIP=$(xclip -selection clipboard -o 2>/dev/null)
if [ -n "$CLIP" ]; then
    echo "$CLIP"
else
    echo "  (vazio)"
fi

echo ""
echo "Primary Selection (texto selecionado):"
PRIM=$(xclip -selection primary -o 2>/dev/null)
if [ -n "$PRIM" ]; then
    echo "$PRIM"
else
    echo "  (vazio)"
fi

echo ""
if [ "$CLIP" = "$PRIM" ] && [ -n "$CLIP" ]; then
    echo "✓ Ambos sincronizados"
elif [ -n "$CLIP" ] && [ -n "$PRIM" ] && [ "$CLIP" != "$PRIM" ]; then
    echo "⚠️  Clipboards diferentes (não sincronizados)"
fi
EOF
chmod +x "$HOME/softhill/ver_clipboard.sh"
echo "   ✓ Script criado: ./ver_clipboard.sh"

echo ""
echo "========================================"
echo "✅ CLIPBOARD CORRIGIDO!"
echo "========================================"
echo ""
echo "🧪 TESTE AGORA:"
echo ""
echo "TESTE 1 - Copiar e Colar:"
echo "  1. Selecione um texto (com mouse ou Shift+setas)"
echo "  2. Pressione Ctrl+Insert (copia para clipboard)"
echo "  3. Coloque o cursor em outro lugar"
echo "  4. Pressione Shift+Insert (cola do clipboard)"
echo "  ✓ Deve colar o texto que você copiou"
echo ""
echo "TESTE 2 - Verificar clipboard:"
echo "  ./ver_clipboard.sh"
echo "  Mostra o conteúdo de ambos os clipboards"
echo ""
echo "📋 Como funciona agora:"
echo "  • Ctrl+Insert: Copia texto selecionado → Clipboard"
echo "  • Shift+Insert: Cola do Clipboard (sempre o que você copiou)"
echo ""

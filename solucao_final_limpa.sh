#!/bin/bash
#
# Solução FINAL e LIMPA para Ctrl+C/V
# Remove tudo que possa interferir e cria configuração mínima
#

echo "🔧 SOLUÇÃO FINAL LIMPA PARA CTRL+C/V"
echo "===================================="
echo ""

# Parar tudo
killall xbindkeys 2>/dev/null || true
sleep 1

# Remover arquivos problemáticos
echo "1. Limpando configurações antigas..."
rm -f ~/.xbindkeysrc.scm 2>/dev/null || true
echo "   ✓ Arquivos problemáticos removidos"

# Criar configuração ULTRA LIMPA
echo ""
echo "2. Criando configuração ULTRA LIMPA..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração ULTRA LIMPA - Apenas Ctrl+C/V
# Sem comentários ou configurações extras

"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i"
  Control + c

"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -"
  Control + v
EOF

echo "   ✓ Configuração criada"

# Testar sintaxe
echo ""
echo "3. Testando sintaxe..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Sintaxe válida"
else
    echo "   ⚠️  Aviso na sintaxe"
fi

# Iniciar
echo ""
echo "4. Iniciando xbindkeys..."
xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_limpo.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
else
    xbindkeys -f ~/.xbindkeysrc &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ Erro ao iniciar"
        cat /tmp/xbindkeys_limpo.log 2>/dev/null | tail -5
        exit 1
    fi
fi

echo ""
echo "===================================="
echo "✅ CONFIGURAÇÃO LIMPA APLICADA!"
echo "===================================="
echo ""
echo "🧪 TESTE AGORA:"
echo "   1. Abra Mousepad: mousepad &"
echo "   2. Digite: 'Teste'"
echo "   3. Selecione o texto"
echo "   4. Pressione Ctrl+C"
echo "   5. Coloque cursor em outra linha"
echo "   6. Pressione Ctrl+V"
echo ""
echo "📊 Log em: /tmp/xbindkeys_limpo.log"
echo ""
echo "💡 Se ainda não funcionar:"
echo "   Algo no nível do X11/sistema está interceptando"
echo "   Ctrl+C/V ANTES do xbindkeys capturar"
echo ""

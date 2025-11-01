#!/bin/bash
#
# Testar configuração diretamente e simplificada
#

echo "🧪 TESTANDO CONFIGURAÇÃO DIRETA"
echo "=============================="
echo ""

# Parar tudo
killall xbindkeys 2>/dev/null || true
sleep 2

# Criar configuração MUITO SIMPLES primeiro
echo "1. Criando configuração MUITO SIMPLES..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração MUITO SIMPLES para testar

# Ctrl+Insert - Copiar (sabemos que funciona)
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  Control + Insert

# Shift+Insert - Colar (sabemos que funciona)
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null"
  Shift + Insert
EOF

echo "   ✓ Configuração simples criada (apenas Ctrl+Insert e Shift+Insert)"

# Iniciar xbindkeys
echo ""
echo "2. Iniciando xbindkeys..."
xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_teste.log 2>&1 &
sleep 3

if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys iniciado (PID: $(pgrep xbindkeys))"
    echo ""
    echo "🧪 TESTE AGORA:"
    echo "   1. Selecione um texto"
    echo "   2. Pressione Ctrl+Insert (deve copiar)"
    echo "   3. Pressione Shift+Insert (deve colar)"
    echo ""
    echo "Se isso funcionar, vamos adicionar Ctrl+C/V depois"
else
    echo "   ❌ Erro ao iniciar xbindkeys"
    cat /tmp/xbindkeys_teste.log | tail -10
fi

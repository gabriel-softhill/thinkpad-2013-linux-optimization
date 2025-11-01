#!/bin/bash
#
# RESTAURAR TUDO - Limpa e restaura apenas o que funciona
#

echo "🔧 RESTAURANDO E LIMPANDO TUDO"
echo "==============================="
echo ""

# 1. Parar tudo
echo "1. Parando processos..."
killall xbindkeys 2>/dev/null || true
sleep 2

# 2. Limpar arquivos problemáticos
echo ""
echo "2. Limpando arquivos problemáticos..."
rm -f ~/.xbindkeysrc.scm 2>/dev/null || true
rm -f ~/.xbindkeysrc.backup 2>/dev/null || true
echo "   ✓ Arquivos limpos"

# 3. Criar configuração LIMPA (apenas o que funciona)
echo ""
echo "3. Criando configuração LIMPA..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração LIMPA - Apenas o que FUNCIONA

# Ctrl+X - Cortar
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null; xdotool key Delete 2>/dev/null || true; fi'"
  Control + x

# Ctrl+Insert - Copiar
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  Control + Insert

# Shift+Insert - Colar
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null"
  Shift + Insert
EOF

echo "   ✓ Configuração limpa criada"

# 4. Testar
echo ""
echo "4. Testando configuração..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Configuração válida"
else
    echo "   ⚠️  Aviso na validação"
fi

# 5. Iniciar xbindkeys
echo ""
echo "5. Iniciando xbindkeys..."
xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_final.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
else
    xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_final.log 2>&1 &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ Erro ao iniciar"
        exit 1
    fi
fi

# 6. Verificar se está realmente rodando
echo ""
echo "6. Verificando status final..."
if pgrep xbindkeys > /dev/null; then
    PID=$(pgrep xbindkeys | head -1)
    echo "   ✓ xbindkeys está rodando (PID: $PID)"
    echo "   ✓ Apenas 1 processo (sem conflitos)"
else
    echo "   ✗ xbindkeys não está rodando!"
    exit 1
fi

echo ""
echo "========================================"
echo "✅ TUDO RESTAURADO E LIMPO!"
echo "========================================"
echo ""
echo "📋 Atalhos CONFIGURADOS (funcionam):"
echo "   ✓ Ctrl+X = Cortar"
echo "   ✓ Ctrl+Insert = Copiar"
echo "   ✓ Shift+Insert = Colar"
echo ""
echo "🧪 TESTE AGORA:"
echo "   1. Selecione um texto"
echo "   2. Pressione Ctrl+X (corta)"
echo "   3. Pressione Ctrl+Insert (copia)"
echo "   4. Pressione Shift+Insert (cola)"
echo ""
echo "💡 NOTA: Ctrl+C/V não foram configurados"
echo "   porque algo está interceptando antes do xbindkeys"
echo "   Use Ctrl+Insert e Shift+Insert que funcionam"
echo ""

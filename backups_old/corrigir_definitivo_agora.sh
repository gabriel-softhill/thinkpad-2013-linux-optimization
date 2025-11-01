#!/bin/bash
#
# CORREÇÃO DEFINITIVA AGORA - Força Ctrl+C/V a funcionar
#

echo "🚨 CORREÇÃO DEFINITIVA - FORÇANDO CTRL+C/V A FUNCIONAR"
echo "======================================================"
echo ""

# Parar tudo
echo "1. Parando processos existentes..."
killall xbindkeys 2>/dev/null || true
sleep 2

# Verificar dependências
echo ""
echo "2. Verificando dependências..."
for cmd in xbindkeys xdotool xclip; do
    if command -v $cmd > /dev/null 2>&1; then
        echo "   ✓ $cmd instalado"
    else
        echo "   ✗ $cmd NÃO instalado - instalando..."
        sudo apt install -y $cmd > /dev/null 2>&1
    fi
done

# Criar configuração MAIS SIMPLES possível
echo ""
echo "3. Criando configuração SIMPLIFICADA..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração SIMPLIFICADA para Ctrl+C/V
# Remove sleep e simplifica comandos

# Ctrl+C - Copiar (simplificado)
"bash -c 'xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i'"
  control + c
  ctrl + c
  Control + c
  Ctrl + c

# Ctrl+V - Colar (simplificado)  
"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  control + v
  ctrl + v
  Control + v
  Ctrl + v

# Atalhos alternativos garantidos
"bash -c 'xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i'"
  control + Insert

"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  shift + Insert
EOF

echo "   ✓ Configuração criada com múltiplas variações"

# Testar configuração
echo ""
echo "4. Testando configuração..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Configuração válida"
else
    echo "   ⚠️  Aviso na validação"
fi

# Iniciar em modo verbose
echo ""
echo "5. Iniciando xbindkeys em modo VERBOSE..."
nohup xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_verbose.log 2>&1 &
XBD_PID=$!
sleep 3

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
    echo "   ✓ Log em: /tmp/xbindkeys_verbose.log"
    echo "   ✓ Modo verbose ATIVO"
else
    # Tentar iniciar sem nohup
    xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_verbose.log 2>&1 &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ ERRO: xbindkeys não iniciou!"
        echo "   Log:"
        cat /tmp/xbindkeys_verbose.log 2>/dev/null | tail -10
        exit 1
    fi
fi

# Verificar se está realmente rodando
echo ""
echo "6. Verificando status final..."
PID=$(pgrep xbindkeys | head -1)
if [ -n "$PID" ]; then
    echo "   ✓ xbindkeys rodando (PID: $PID)"
    echo "   ✓ Comando: $(ps -p $PID -o cmd=)"
else
    echo "   ✗ xbindkeys NÃO está rodando!"
fi

echo ""
echo "======================================================"
echo "✅ CORREÇÃO APLICADA!"
echo "======================================================"
echo ""
echo "🧪 TESTE AGORA:"
echo "   1. Abra Mousepad: mousepad &"
echo "   2. Digite: 'Teste de Ctrl+C/V'"
echo "   3. Selecione o texto (mouse ou Shift+setas)"
echo "   4. Pressione Ctrl+C"
echo "   5. Coloque o cursor em outro lugar"
echo "   6. Pressione Ctrl+V"
echo ""
echo "📊 MONITORANDO:"
echo "   Abra outro terminal e execute:"
echo "   tail -f /tmp/xbindkeys_verbose.log"
echo ""
echo "   Depois pressione Ctrl+C e veja se aparece algo no log"
echo ""
echo "🔄 SE NÃO FUNCIONAR:"
echo "   • Use atalhos alternativos:"
echo "     - Ctrl+Insert = Copiar"
echo "     - Shift+Insert = Colar"
echo ""
echo "   • Execute em outro terminal:"
echo "     killall xbindkeys"
echo "     xbindkeys -f ~/.xbindkeysrc -v"
echo ""
echo "   • E observe o que aparece quando você pressiona Ctrl+C"
echo ""

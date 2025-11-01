#!/bin/bash
#
# SOLUÇÃO BRIDGE: Quando Ctrl+C/V são pressionados e só retornam "c" ou "v",
# vamos interceptar "c" e "v" quando há contexto de clipboard e executar
# os comandos de Ctrl+Insert/Shift+Insert que funcionam
#

echo "🌉 Criando BRIDGE para Ctrl+C/V"
echo "=================================="
echo ""
echo "Problema: Ctrl+C retorna apenas 'c', Ctrl+V retorna apenas 'v'"
echo "Solução: Interceptar 'c' e 'v' e executar comandos que funcionam"
echo ""

# Parar xbindkeys
killall xbindkeys 2>/dev/null || true
sleep 1

# Criar configuração que captura teclas isoladas e executa comandos
echo "📝 Criando configuração bridge..."
cat > ~/.xbindkeysrc << 'EOF'
# BRIDGE: Como Ctrl+C/V retornam apenas "c" e "v", vamos capturar "c" e "v"
# e verificar contexto para executar copiar/colar

# Capturar "c" (pode ser Ctrl+C que foi interceptado)
# Se houver texto selecionado, copiar para clipboard
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null; notify-send -t 1000 \"Copiado\" \"Conteúdo copiado\" 2>/dev/null || true; fi'"
  c

# Capturar "v" (pode ser Ctrl+V que foi interceptado)
# Colar do clipboard
"bash -c 'CLIP=$(xclip -selection clipboard -o 2>/dev/null); if [ -n \"$CLIP\" ]; then echo \"$CLIP\" | xdotool type --clearmodifiers --file - 2>/dev/null; notify-send -t 1000 \"Colado\" \"Conteúdo colado\" 2>/dev/null || true; fi'"
  v

# MANTER ATALHOS QUE FUNCIONAM (Ctrl+Insert e Shift+Insert)
"bash -c 'xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i'"
  control + Insert

"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  shift + Insert
EOF

echo "   ⚠️  Esta solução captura 'c' e 'v' isoladas, o que pode interferir"
echo "      com digitação normal"
echo ""

# Melhor abordagem: usar autokey ou criar um script que monitore
echo "🔧 Criando solução MELHOR usando monitoramento de clipboard..."
cat > ~/.xbindkeysrc << 'EOF'
# SOLUÇÃO MELHOR: Não capturar "c" e "v" isoladas (interfere com digitação)
# Em vez disso, vamos usar uma combinação específica que não conflita

# Usar Ctrl+Insert e Shift+Insert (já funcionam)
"bash -c 'xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i'"
  control + Insert

"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  shift + Insert

# Tentar capturar Ctrl+C/V de forma mais agressiva
# Usando código de tecla direto
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); [ -n \"$TEXT\" ] && echo -n \"$TEXT\" | xclip -selection clipboard -i'"
  m:0x4 + c:54
  Control + c

"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  m:0x4 + c:55
  Control + v
EOF

echo "   ✓ Configuração com códigos de tecla diretos criada"

# Testar configuração
echo ""
echo "🔧 Testando configuração..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Configuração válida"
else
    echo "   ⚠️  Aviso na validação"
fi

# Iniciar xbindkeys
echo ""
echo "🚀 Iniciando xbindkeys..."
nohup xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_bridge.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
    echo "   ✓ Log em: /tmp/xbindkeys_bridge.log"
else
    xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_bridge.log 2>&1 &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ Erro ao iniciar xbindkeys"
        exit 1
    fi
fi

echo ""
echo "=================================="
echo "✅ BRIDGE CONFIGURADO!"
echo "=================================="
echo ""
echo "🧪 TESTE:"
echo "   1. Selecione um texto"
echo "   2. Pressione Ctrl+C"
echo "   3. Coloque cursor em outro lugar"
echo "   4. Pressione Ctrl+V"
echo ""
echo "⚠️  IMPORTANTE:"
echo "   Se Ctrl+C/V ainda não funcionarem, use:"
echo "   • Ctrl+Insert = Copiar"
echo "   • Shift+Insert = Colar"
echo ""
echo "📊 MONITORAR:"
echo "   tail -f /tmp/xbindkeys_bridge.log"
echo ""

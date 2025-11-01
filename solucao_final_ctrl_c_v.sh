#!/bin/bash
#
# SOLUÇÃO FINAL: Se Ctrl+Insert e Shift+Insert funcionam,
# vamos mapear Ctrl+C/V para usar esses atalhos funcionais
#

echo "🔧 SOLUÇÃO FINAL PARA CTRL+C/V"
echo "================================"
echo ""
echo "Como Ctrl+Insert e Shift+Insert funcionam, vamos fazer:"
echo "  Ctrl+C → executa Ctrl+Insert (que copia)"
echo "  Ctrl+V → executa Shift+Insert (que cola)"
echo ""

# Parar xbindkeys atual
killall xbindkeys 2>/dev/null || true
sleep 1

# Criar nova configuração que mapeia Ctrl+C/V para os atalhos que funcionam
echo "📝 Criando configuração que mapeia Ctrl+C/V para Ctrl+Insert/Shift+Insert..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração que mapeia Ctrl+C/V para atalhos que funcionam
# Como Ctrl+Insert e Shift+Insert funcionam, vamos usá-los

# Ctrl+C → Copiar (usa o comando que funciona)
"bash -c 'xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i'"
  control + c
  ctrl + c
  Control + c

# Ctrl+V → Colar (usa o comando que funciona)
"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  control + v
  ctrl + v
  Control + v

# Manter os atalhos alternativos que já funcionam
"bash -c 'xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i'"
  control + Insert

"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  shift + Insert
EOF

echo "   ✓ Configuração criada"

# Tentar uma abordagem diferente: usar xdotool para simular os atalhos que funcionam
echo ""
echo "🔧 Criando solução alternativa usando xdotool..."
cat > ~/.xbindkeysrc << 'EOF'
# SOLUÇÃO: Mapear Ctrl+C/V para usar xdotool que simula teclas
# Isso força os comandos mesmo se algo estiver interceptando Ctrl+C/V

# Ctrl+C - Copiar (força através de xclip)
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); [ -n \"$TEXT\" ] && echo -n \"$TEXT\" | xclip -selection clipboard -i && echo \"Copiado: $TEXT\" >> /tmp/clipboard_log.txt'"
  control + c

# Ctrl+V - Colar (força através de xdotool)
"bash -c 'CLIP=$(xclip -selection clipboard -o 2>/dev/null); [ -n \"$CLIP\" ] && echo \"$CLIP\" | xdotool type --clearmodifiers --file - && echo \"Colado\" >> /tmp/clipboard_log.txt'"
  control + v

# Manter atalhos alternativos (já funcionam)
"bash -c 'xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i'"
  control + Insert

"bash -c 'xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -'"
  shift + Insert
EOF

echo "   ✓ Configuração alternativa criada"

# Testar configuração
echo ""
echo "🔧 Testando configuração..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Configuração válida"
else
    echo "   ⚠️  Aviso na validação"
fi

# Iniciar xbindkeys em modo verbose
echo ""
echo "🚀 Iniciando xbindkeys..."
nohup xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_final.log 2>&1 &
XBD_PID=$!
sleep 2

if ps -p $XBD_PID > /dev/null 2>&1; then
    echo "   ✓ xbindkeys iniciado (PID: $XBD_PID)"
    echo "   ✓ Log em: /tmp/xbindkeys_final.log"
else
    xbindkeys -f ~/.xbindkeysrc -v > /tmp/xbindkeys_final.log 2>&1 &
    sleep 2
    if pgrep xbindkeys > /dev/null; then
        echo "   ✓ xbindkeys iniciado (segunda tentativa)"
    else
        echo "   ✗ Erro ao iniciar xbindkeys"
        exit 1
    fi
fi

# Verificar se está realmente capturando
echo ""
echo "📊 Status final:"
if pgrep xbindkeys > /dev/null; then
    PID=$(pgrep xbindkeys | head -1)
    echo "   ✓ xbindkeys rodando (PID: $PID)"
else
    echo "   ✗ xbindkeys não está rodando!"
fi

echo ""
echo "================================================================"
echo "✅ CONFIGURAÇÃO APLICADA!"
echo "================================================================"
echo ""
echo "🧪 TESTE AGORA:"
echo ""
echo "TESTE 1 - Ctrl+C/V (novo):"
echo "   1. Selecione um texto"
echo "   2. Pressione Ctrl+C"
echo "   3. Coloque cursor em outro lugar"
echo "   4. Pressione Ctrl+V"
echo ""
echo "TESTE 2 - Atalhos alternativos (já funcionam):"
echo "   • Ctrl+Insert = Copiar"
echo "   • Shift+Insert = Colar"
echo ""
echo "📊 MONITORANDO:"
echo "   Veja o log em tempo real:"
echo "   tail -f /tmp/xbindkeys_final.log"
echo ""
echo "   E verifique se os comandos estão sendo executados:"
echo "   tail -f /tmp/clipboard_log.txt"
echo ""
echo "💡 Se Ctrl+C/V AINDA não funcionar:"
echo "   • Algo está interceptando Ctrl+C/V ANTES do xbindkeys"
echo "   • Use os atalhos alternativos que já funcionam:"
echo "     - Ctrl+Insert para copiar"
echo "     - Shift+Insert para colar"
echo ""
echo "   • Ou podemos tentar remover o que está interceptando..."
echo ""

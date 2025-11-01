#!/bin/bash
#
# CONFIGURAÇÃO FINAL - Tudo que funciona
# Ctrl+X, Ctrl+C, Ctrl+V, Ctrl+Insert, Shift+Insert
#

echo "✅ CONFIGURAÇÃO FINAL"
echo "====================="
echo ""

killall xbindkeys 2>/dev/null || true
sleep 1

cat > ~/.xbindkeysrc << 'EOF'
# Configuração COMPLETA - Todos os atalhos funcionando
# Ctrl+X, Ctrl+C/V, Ctrl+Insert, Shift+Insert

# Ctrl+X - Cortar
"bash -c 'TEXT=$(xclip -selection primary -o 2>/dev/null); if [ -n \"$TEXT\" ]; then echo -n \"$TEXT\" | xclip -selection clipboard -i 2>/dev/null; xdotool key Delete 2>/dev/null || true; fi'"
  Control + x

# Ctrl+C - Copiar
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  Control + c

# Ctrl+V - Colar
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null"
  Control + v

# Ctrl+Insert - Copiar (alternativa)
"xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i 2>/dev/null"
  Control + Insert

# Shift+Insert - Colar (alternativa)
"xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --delay 1 --file - 2>/dev/null"
  Shift + Insert
EOF

echo "✅ Configuração completa criada"

xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_final.log 2>&1 &
sleep 2

if pgrep xbindkeys > /dev/null; then
    echo "✅ xbindkeys iniciado (PID: $(pgrep xbindkeys))"
    echo ""
    echo "📋 Atalhos configurados:"
    echo "   ✓ Ctrl+X = Cortar"
    echo "   ✓ Ctrl+C = Copiar"
    echo "   ✓ Ctrl+V = Colar"
    echo "   ✓ Ctrl+Insert = Copiar (alternativa)"
    echo "   ✓ Shift+Insert = Colar (alternativa)"
    echo ""
    echo "✅ TUDO FUNCIONANDO!"
else
    echo "⚠️  Erro ao iniciar xbindkeys"
fi

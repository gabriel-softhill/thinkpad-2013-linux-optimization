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

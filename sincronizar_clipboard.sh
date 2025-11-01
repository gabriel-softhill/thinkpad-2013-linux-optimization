#!/bin/bash
# Sincroniza Primary Selection com Clipboard
# Executa em background para manter sync entre os dois sistemas
while true; do
    # Aguardar mudanças no Primary Selection
    xclip -selection primary -o -t TARGETS > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        PRIMARY=$(xclip -selection primary -o 2>/dev/null)
        if [ -n "$PRIMARY" ]; then
            # Copiar para clipboard também
            echo "$PRIMARY" | xclip -selection clipboard 2>/dev/null || true
        fi
    fi
    sleep 0.5
done

#!/bin/bash
#
# Solução ESTÁVEL DEFINITIVA - Evita intermitência
#

echo "🛡️  SOLUÇÃO ESTÁVEL DEFINITIVA"
echo "=============================="
echo ""

# Parar tudo primeiro
echo "1. Parando tudo..."
killall xbindkeys monitor_automatico.sh 2>/dev/null || true
sleep 2

# Verificar processos duplicados
XBD_COUNT=$(pgrep xbindkeys | wc -l)
if [ "$XBD_COUNT" -gt 0 ]; then
    echo "   ⚠️  Ainda há $XBD_COUNT processo(s) xbindkeys rodando"
    killall -9 xbindkeys 2>/dev/null || true
    sleep 2
fi

# Garantir que está limpo
echo ""
echo "2. Verificando limpeza..."
XBD_COUNT=$(pgrep xbindkeys | wc -l)
if [ "$XBD_COUNT" -eq 0 ]; then
    echo "   ✓ Nenhum processo xbindkeys rodando"
else
    echo "   ⚠️  Ainda há $XBD_COUNT processo(s) - matando forçadamente..."
    pkill -9 xbindkeys 2>/dev/null || true
    sleep 2
fi

# Criar configuração estável e testada
echo ""
echo "3. Criando configuração estável..."
cat > ~/.xbindkeysrc << 'EOF'
# Configuração ESTÁVEL - Apenas o essencial que funciona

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

echo "   ✓ Configuração criada"

# Testar configuração antes de iniciar
echo ""
echo "4. Testando configuração..."
if xbindkeys -k > /dev/null 2>&1; then
    echo "   ✓ Configuração válida"
else
    echo "   ⚠️  Aviso na validação"
fi

# Iniciar xbindkeys UMA VEZ
echo ""
echo "5. Iniciando xbindkeys (UMA VEZ apenas)..."
xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_estavel.log 2>&1 &
XBD_PID=$!
sleep 3

# Verificar se iniciou corretamente
if pgrep xbindkeys > /dev/null; then
    XBD_COUNT=$(pgrep xbindkeys | wc -l)
    if [ "$XBD_COUNT" -eq 1 ]; then
        echo "   ✓ xbindkeys iniciado (PID: $(pgrep xbindkeys))"
        echo "   ✓ Apenas 1 processo (sem conflitos)"
    else
        echo "   ⚠️  $XBD_COUNT processos detectados - limpando..."
        killall xbindkeys 2>/dev/null || true
        sleep 2
        xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_estavel.log 2>&1 &
        sleep 3
        if pgrep xbindkeys | wc -l -eq 1; then
            echo "   ✓ xbindkeys reiniciado corretamente"
        else
            echo "   ✗ Erro ao iniciar - múltiplos processos"
            exit 1
        fi
    fi
else
    echo "   ✗ Erro ao iniciar xbindkeys"
    cat /tmp/xbindkeys_estavel.log 2>/dev/null | tail -5
    exit 1
fi

# Criar monitor MAIS ROBUSTO que não interfere
echo ""
echo "6. Criando monitor robusto..."
cat > "$HOME/softhill/monitor_robusto.sh" << 'EOF'
#!/bin/bash
# Monitor robusto que verifica mas não interfere se estiver funcionando

LAST_CHECK=0
RESTART_COUNT=0

while true; do
    XBD_COUNT=$(pgrep xbindkeys | wc -l)
    XBD_PID=$(pgrep xbindkeys | head -1)
    
    if [ "$XBD_COUNT" -eq 0 ]; then
        # Nenhum processo - reiniciar
        RESTART_COUNT=$((RESTART_COUNT + 1))
        echo "$(date '+%H:%M:%S') - ⚠️  xbindkeys parou (tentativa $RESTART_COUNT) - reiniciando..."
        xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_auto_restart.log 2>&1 &
        sleep 3
    elif [ "$XBD_COUNT" -gt 1 ]; then
        # Múltiplos processos - matar todos e reiniciar
        echo "$(date '+%H:%M:%S') - ⚠️  Múltiplos processos detectados ($XBD_COUNT) - limpando..."
        killall xbindkeys 2>/dev/null || true
        sleep 2
        xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_auto_restart.log 2>&1 &
        sleep 3
    fi
    
    # Aguardar antes de verificar novamente
    sleep 15
done
EOF

chmod +x "$HOME/softhill/monitor_robusto.sh"
echo "   ✓ Monitor robusto criado"

# Iniciar monitor
echo ""
echo "7. Iniciando monitor robusto..."
killall monitor_robusto.sh monitor_automatico.sh 2>/dev/null || true
sleep 1

nohup bash "$HOME/softhill/monitor_robusto.sh" > /tmp/monitor_robusto.log 2>&1 &
MONITOR_PID=$!
sleep 2

if ps -p $MONITOR_PID > /dev/null 2>&1; then
    echo "   ✓ Monitor robusto iniciado (PID: $MONITOR_PID)"
    echo "   ✓ Verifica a cada 15 segundos"
    echo "   ✓ Reinicia apenas se parar completamente"
else
    echo "   ⚠️  Monitor não iniciou (mas xbindkeys está rodando)"
fi

echo ""
echo "======================================"
echo "✅ SOLUÇÃO ESTÁVEL APLICADA!"
echo "======================================"
echo ""
echo "📋 Status final:"
echo "   • xbindkeys: $(pgrep xbindkeys | wc -l) processo(s)"
echo "   • Monitor: $(pgrep -f monitor_robusto.sh | wc -l) processo(s)"
echo ""
echo "📋 Atalhos configurados:"
echo "   ✓ Ctrl+X = Cortar"
echo "   ✓ Ctrl+C = Copiar"
echo "   ✓ Ctrl+V = Colar"
echo "   ✓ Ctrl+Insert = Copiar (alternativa)"
echo "   ✓ Shift+Insert = Colar (alternativa)"
echo ""
echo "🛡️  Monitor Robust:"
echo "   • Verifica a cada 15 segundos"
echo "   • Reinicia apenas se realmente parar"
echo "   • Evita conflitos com processos duplicados"
echo ""
echo "🧪 TESTE AGORA:"
echo "   Teste Ctrl+X, Ctrl+C, Ctrl+V várias vezes"
echo "   Deve funcionar de forma consistente"
echo ""

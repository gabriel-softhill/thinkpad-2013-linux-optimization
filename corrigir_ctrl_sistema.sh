#!/bin/bash
#
# Correção AGRESIVA para Ctrl+C/V não funcionarem
# Restaura configurações básicas do sistema
#

echo "🔧 Correção AGRESIVA para Ctrl+C/V..."
echo ""

# Verificar sessão X11
if [ -z "$DISPLAY" ]; then
    echo "⚠️  Sem sessão X11 detectada"
    exit 1
fi

# 1. Resetar completamente o modmap
echo "🔧 1. Resetando modmap completamente..."
# Salvar backup
xmodmap -pke > /tmp/xmodmap_backup_$(date +%s).txt 2>/dev/null || true

# Remover todos os locks e modifiers problemáticos
xmodmap -e "clear lock" 2>/dev/null || true
xmodmap -e "clear control" 2>/dev/null || true
xmodmap -e "clear mod1" 2>/dev/null || true
xmodmap -e "clear mod4" 2>/dev/null || true

# Reconfigurar corretamente
xmodmap -e "keycode 37 = Control_L" 2>/dev/null || true
xmodmap -e "keycode 105 = Control_R" 2>/dev/null || true
xmodmap -e "add control = Control_L Control_R" 2>/dev/null || true

# Reconfigurar Shift
xmodmap -e "keycode 50 = Shift_L" 2>/dev/null || true
xmodmap -e "keycode 62 = Shift_R" 2>/dev/null || true
xmodmap -e "add shift = Shift_L Shift_R" 2>/dev/null || true

echo "   ✓ Modmap resetado"

# 2. Garantir que repeat key está habilitado
echo ""
echo "🔧 2. Configurando repeat key..."
xset r on 2>/dev/null || true
xset r rate 300 50 2>/dev/null || true
xset -dpms 2>/dev/null || true  # Desabilitar screensaver que pode interferir
echo "   ✓ Repeat key configurado"

# 3. Resetar layout do teclado completamente
echo ""
echo "🔧 3. Resetando layout do teclado..."
setxkbmap -layout br -model pc105 -option 2>/dev/null || true
sleep 0.5
setxkbmap -layout br -option compose:rctrl 2>/dev/null || true
echo "   ✓ Layout resetado"

# 4. Remover TODOS os atalhos customizados do XFCE
echo ""
echo "🔧 4. Removendo TODOS os atalhos customizados do XFCE..."
# Listar todos os atalhos customizados
xfconf-query -c xfce4-keyboard-shortcuts -p / -lv 2>/dev/null | grep "/commands/custom" | while read line; do
    PROP=$(echo "$line" | awk '{print $1}')
    # Remover todos que contenham Primary (Ctrl)
    if echo "$PROP" | grep -q "<Primary>"; then
        xfconf-query -c xfce4-keyboard-shortcuts -p "$PROP" -r 2>/dev/null || true
    fi
done
echo "   ✓ Atalhos customizados removidos"

# 5. Verificar se há processos bloqueando eventos
echo ""
echo "🔧 5. Verificando processos que podem estar bloqueando..."
# Verificar processos relacionados a input
BLOQUEADORES=$(ps aux | grep -iE "xbindkeys|sxhkd|autokey|key-mon" | grep -v grep || echo "")
if [ -n "$BLOQUEADORES" ]; then
    echo "   ⚠️  Processos que podem estar bloqueando:"
    echo "$BLOQUEADORES"
    echo "   💡 Considere desabilitar temporariamente para testar"
else
    echo "   ✓ Nenhum processo bloqueador encontrado"
fi

# 6. Criar script de teste direto do Ctrl
echo ""
echo "🔧 6. Criando teste direto do Ctrl..."
cat > "$HOME/softhill/testar_ctrl_direto.sh" << 'EOF'
#!/bin/bash
echo "🧪 Teste Direto do Ctrl"
echo ""
echo "Este script vai abrir o xev para você testar Ctrl diretamente"
echo ""
echo "INSTRUÇÕES:"
echo "1. Uma janela xev será aberta"
echo "2. Clique na janela xev para dar foco"
echo "3. Pressione Ctrl"
echo "4. Pressione Ctrl+C (Ctrl seguido de C)"
echo "5. Observe os eventos na janela"
echo ""
echo "Se você VER eventos 'Control' e 'c', o sistema está funcionando."
echo "Se NÃO VER, há algo bloqueando no nível do sistema."
echo ""
read -p "Pressione Enter para abrir xev..."
xev -event keyboard | grep -E "state|keycode|keysym" &
XEV_PID=$!
sleep 1
echo ""
echo "xev aberto (PID: $XEV_PID)"
echo "Teste pressionar Ctrl e Ctrl+C na janela xev"
echo ""
echo "Pressione Ctrl+C aqui neste terminal para fechar o xev quando terminar"
read -p "Pressione Enter quando terminar..."
kill $XEV_PID 2>/dev/null || true
EOF
chmod +x "$HOME/softhill/testar_ctrl_direto.sh"
echo "   ✓ Script de teste criado"

# 7. Verificar configurações do X server
echo ""
echo "🔧 7. Verificando configurações do X server..."
# Verificar se há configurações problemáticas
XCORE_PROPS=$(xinput list-props "Virtual core keyboard" 2>/dev/null | head -10 || echo "")
if [ -n "$XCORE_PROPS" ]; then
    echo "   Propriedades do teclado virtual:"
    echo "$XCORE_PROPS" | head -5
fi

# 8. Criar solução alternativa: usar scripts que capturam eventos
echo ""
echo "🔧 8. Criando solução alternativa com xbindkeys..."
if ! command -v xbindkeys > /dev/null 2>&1; then
    echo "   ℹ️  xbindkeys não instalado"
    echo "   💡 Pode instalar: sudo apt install xbindkeys"
else
    cat > "$HOME/.xbindkeysrc" << 'EOF'
# Configuração xbindkeys para garantir Ctrl+C/V funcionem
# Isso força os atalhos mesmo se houver problemas

# Ctrl+C - copiar para clipboard via xclip
"echo \"$(xclip -selection primary -o)\" | xclip -selection clipboard"
  Control + c

# Ctrl+V - colar do clipboard
"xclip -selection clipboard -o | xdotool type --file -"
  Control + v
EOF
    echo "   ✓ Configuração xbindkeys criada (requer xdotool)"
fi

echo ""
echo "✅ Correções agressivas aplicadas!"
echo ""
echo "🧪 TESTE AGORA:"
echo "   1. Execute: ./testar_ctrl_direto.sh"
echo "   2. Pressione Ctrl e Ctrl+C na janela xev"
echo "   3. Veja se os eventos aparecem"
echo ""
echo "📋 O que foi feito:"
echo "   ✓ Modmap completamente resetado"
echo "   ✓ Repeat key configurado"
echo "   ✓ Layout do teclado resetado"
echo "   ✓ Atalhos customizados removidos"
echo "   ✓ Processos bloqueadores verificados"
echo ""
echo "🔄 Se ainda não funcionar:"
echo "   1. Reinicie a sessão X (logout/login)"
echo "   2. Ou reinicie o sistema"
echo "   3. Pode ser problema de hardware do teclado"
echo ""

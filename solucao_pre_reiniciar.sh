#!/bin/bash
#
# SOLUÇÃO ANTES DE REINICIAR
# Garante que tudo esteja configurado corretamente para funcionar após reiniciar
#

echo "🔧 Configurando TUDO antes de reiniciar..."
echo ""

# 1. Garantir que xbindkeys está configurado corretamente
echo "📝 1. Verificando configuração do xbindkeys..."
if [ -f "$HOME/.xbindkeysrc" ]; then
    echo "   ✓ Arquivo ~/.xbindkeysrc existe"
    
    # Verificar se tem Ctrl+C e Ctrl+V
    if grep -q "control + c" "$HOME/.xbindkeysrc" && grep -q "control + v" "$HOME/.xbindkeysrc"; then
        echo "   ✓ Configuração de Ctrl+C/V encontrada"
    else
        echo "   ⚠️  Configuração pode estar incompleta"
    fi
else
    echo "   ✗ Arquivo ~/.xbindkeysrc NÃO existe!"
    echo "   💡 Execute: ./solucao_definitiva_teclado.sh"
    exit 1
fi

# 2. Garantir autostart está criado
echo ""
echo "📝 2. Verificando autostart..."
AUTOSTART="$HOME/.config/autostart/xbindkeys-clipboard.desktop"
if [ -f "$AUTOSTART" ]; then
    echo "   ✓ Autostart existe"
    
    # Verificar se está executável
    if [ -x "$AUTOSTART" ]; then
        echo "   ✓ Autostart é executável"
    else
        chmod +x "$AUTOSTART"
        echo "   ✓ Autostart agora é executável"
    fi
else
    echo "   ✗ Autostart NÃO existe!"
    echo "   💡 Criando autostart..."
    
    mkdir -p "$HOME/.config/autostart"
    cat > "$AUTOSTART" << EOF
[Desktop Entry]
Type=Application
Name=xbindkeys Clipboard Fix
Comment=Força Ctrl+C/V a funcionar
Exec=sh -c 'sleep 3 && xbindkeys -f $HOME/.xbindkeysrc'
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
X-XFCE-Autostart-enabled=true
StartupNotify=false
EOF
    chmod +x "$AUTOSTART"
    echo "   ✓ Autostart criado"
fi

# 3. Adicionar ao .bashrc como backup
echo ""
echo "📝 3. Adicionando ao .bashrc como backup..."
if ! grep -q "xbindkeys.*\.xbindkeysrc" "$HOME/.bashrc" 2>/dev/null; then
    echo "" >> "$HOME/.bashrc"
    echo "# Forçar Ctrl+C/V funcionarem" >> "$HOME/.bashrc"
    echo "[ -f ~/.xbindkeysrc ] && command -v xbindkeys > /dev/null && pgrep xbindkeys > /dev/null || xbindkeys -f ~/.xbindkeysrc &" >> "$HOME/.bashrc"
    echo "   ✓ Adicionado ao .bashrc"
else
    echo "   ✓ Já está no .bashrc"
fi

# 4. Garantir que dependências estão instaladas
echo ""
echo "📝 4. Verificando dependências..."
MISSING=""
for cmd in xbindkeys xdotool xclip; do
    if ! command -v $cmd > /dev/null 2>&1; then
        MISSING="$MISSING $cmd"
    fi
done

if [ -z "$MISSING" ]; then
    echo "   ✓ Todas as dependências instaladas"
else
    echo "   ⚠️  Faltam dependências:$MISSING"
    echo "   💡 Execute: sudo apt install$MISSING"
fi

# 5. Criar script de verificação pós-reinicialização
echo ""
echo "📝 5. Criando script de verificação pós-reinicialização..."
cat > "$HOME/softhill/verificar_apos_reiniciar.sh" << 'EOF'
#!/bin/bash
echo "🔍 Verificando após reinicialização..."
echo ""

echo "1. Verificando se xbindkeys está rodando:"
if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys está rodando (PID: $(pgrep xbindkeys))"
else
    echo "   ✗ xbindkeys NÃO está rodando!"
    echo ""
    echo "   Execute manualmente:"
    echo "     xbindkeys -f ~/.xbindkeysrc &"
    echo ""
fi

echo ""
echo "2. Teste Ctrl+C/V:"
echo "   • Selecione um texto"
echo "   • Pressione Ctrl+C"
echo "   • Pressione Ctrl+V"
echo ""
echo "Se não funcionar, execute:"
echo "   ./solucao_definitiva_teclado.sh"
EOF
chmod +x "$HOME/softhill/verificar_apos_reiniciar.sh"
echo "   ✓ Script de verificação criado"

echo ""
echo "===================================="
echo "✅ TUDO CONFIGURADO PARA REINICIAR!"
echo "===================================="
echo ""
echo "📋 O que foi feito:"
echo "   ✓ Configuração do xbindkeys verificada"
echo "   ✓ Autostart criado e configurado"
echo "   ✓ Backup no .bashrc adicionado"
echo "   ✓ Dependências verificadas"
echo "   ✓ Script de verificação pós-reinício criado"
echo ""
echo "🔄 AGORA PODE REINICIAR:"
echo "   1. Faça logout e login (ou reinicie)"
echo "   2. Após reiniciar, execute:"
echo "      ./verificar_apos_reiniciar.sh"
echo ""
echo "💡 ANTES DE REINICIAR, você pode testar:"
echo "   • Execute: ./testar_xbindkeys_direto.sh"
echo "   • Isso mostra se xbindkeys está capturando eventos"
echo ""

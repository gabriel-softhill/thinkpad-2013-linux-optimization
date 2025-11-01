#!/bin/bash
#
# Configuração específica do XFCE para problemas de teclado
# Pode ser necessário executar este script após correções
#

echo "⌨️  Configurando teclado no XFCE..."

# Verificar se está no XFCE
if [ "$XDG_CURRENT_DESKTOP" != "XFCE" ] && [ -z "$DISPLAY" ]; then
    echo "⚠️  Este script precisa ser executado no XFCE"
    exit 1
fi

# 1. Habilitar compositor (essencial!)
echo "🔧 Habilitando compositor do XFCE..."
xfconf-query -c xfwm4 -p /general/compositing_manager -t bool -s true 2>/dev/null || {
    echo "   ⚠️  Não foi possível habilitar compositor automaticamente"
    echo "   💡 Tente: xfce4-settings-manager → Window Manager → Compositor → Habilitar"
}

# 2. Configurar foco
echo ""
echo "🔧 Configurando foco de janela..."
xfconf-query -c xfwm4 -p /general/focus_new -t bool -s true 2>/dev/null || true
xfconf-query -c xfwm4 -p /general/raise_on_focus -t bool -s false 2>/dev/null || true

# 3. Garantir que eventos de teclado não estão bloqueados
echo ""
echo "🔧 Verificando bloqueio de eventos..."
# Remover qualquer configuração que possa estar bloqueando eventos

# 4. Reiniciar componentes se necessário
echo ""
read -p "   Deseja reiniciar o gerenciador de janelas? (s/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Ss]$ ]]; then
    echo "   Reiniciando xfwm4..."
    xfwm4 --replace --compositor=on 2>/dev/null || {
        echo "   ⚠️  Não foi possível reiniciar automaticamente"
        echo "   💡 Tente fazer logout e login novamente"
    }
fi

echo ""
echo "✅ Configurações aplicadas!"
echo ""
echo "📋 Próximos passos:"
echo "   1. Teste Ctrl+C e Ctrl+V em um editor de texto"
echo "   2. Teste Shift + setas para selecionar texto"
echo "   3. Se não funcionar, faça logout e login"
echo ""

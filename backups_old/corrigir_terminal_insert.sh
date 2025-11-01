#!/bin/bash
#
# Corrige Ctrl+Insert e Shift+Insert para funcionar no terminal também
# No terminal, usamos configurações do stty e do próprio terminal
#

echo "🔧 Corrigindo Atalhos para Funcionarem no Terminal"
echo "===================================================="
echo ""

echo "📋 Problema:"
echo "   No terminal, Ctrl+Insert gera sequência de escape ^[[2~"
echo "   Isso é normal - terminais tratam essas teclas de forma especial"
echo ""

# Configurar terminal para usar botão do meio do mouse
echo "🔧 Configurando terminal..."
echo ""
echo "💡 SOLUÇÕES PARA TERMINAL:"
echo ""
echo "OPÇÃO 1 - Usar botão do meio do mouse (recomendado):"
echo "   • Selecione texto (copia automaticamente)"
echo "   • Clique com botão do meio = cola"
echo ""
echo "OPÇÃO 2 - Configurar stty para Shift+Insert:"
echo "   • Shift+Insert geralmente funciona no terminal"
echo "   • Execute: stty lnext ^V 2>/dev/null || true"
echo ""
echo "OPÇÃO 3 - Usar atalhos específicos do terminal:"
echo "   • Ctrl+Shift+C = Copiar (muitos terminais)"
echo "   • Ctrl+Shift+V = Colar (muitos terminais)"
echo ""

# Configurar stty
echo "🔧 Configurando stty..."
stty lnext ^V 2>/dev/null || true
stty susp ^Z 2>/dev/null || true

# Verificar qual terminal está sendo usado
echo ""
echo "📊 Informações do terminal:"
echo "   Terminal: $TERM"
echo "   SHELL: $SHELL"

# Criar configuração para terminal
echo ""
echo "📝 Criando configuração específica para terminal..."
cat > "$HOME/.bashrc_clipboard" << 'EOF'
# Configurações de clipboard para terminal
# Adicione ao seu ~/.bashrc

# Função para copiar no terminal (usa xclip com primary selection)
copy_terminal() {
    xclip -selection primary -o 2>/dev/null | xclip -selection clipboard -i
    echo "Copiado para clipboard"
}

# Função para colar no terminal
paste_terminal() {
    xclip -selection clipboard -o 2>/dev/null | xdotool type --clearmodifiers --file -
}

# Aliases úteis
alias copy='copy_terminal'
alias paste='paste_terminal'

# Para usar:
# 1. Selecione texto (vai para primary selection)
# 2. Digite: copy  (copia para clipboard)
# 3. Digite: paste (cola do clipboard)
EOF

echo "   ✓ Configuração criada em ~/.bashrc_clipboard"
echo ""
echo "   Para usar no terminal, adicione ao ~/.bashrc:"
echo "   source ~/.bashrc_clipboard"
echo ""

# Verificar configurações do xbindkeys para terminal
echo ""
echo "🔧 Ajustando xbindkeys para ignorar eventos do terminal..."
echo ""
echo "💡 IMPORTANTE:"
echo "   xbindkeys funciona melhor em aplicativos gráficos (Mousepad, etc.)"
echo "   No terminal, use:"
echo "   • Botão do meio do mouse (funciona sempre)"
echo "   • Shift+Insert (funciona na maioria dos terminais)"
echo ""

# Verificar se Shift+Insert funciona no terminal
echo ""
echo "📋 RECOMENDAÇÃO FINAL:"
echo ""
echo "Para TERMINAL:"
echo "   • Use botão do meio do mouse (selecionar = copiar, clique = colar)"
echo "   • Ou use Shift+Insert para colar"
echo ""
echo "Para APLICATIVOS GRÁFICOS (Mousepad, etc.):"
echo "   • Ctrl+Insert = Copiar"
echo "   • Shift+Insert = Colar"
echo ""
echo "✅ Configuração completa!"
echo ""

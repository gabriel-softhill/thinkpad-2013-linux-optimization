#!/bin/bash
#
# SOLUÇÃO usando Autokey (alternativa ao xbindkeys)
# Autokey pode ter mais prioridade na captura de eventos
#

echo "🔧 Configurando Autokey para Ctrl+C/V"
echo "======================================"
echo ""

# Verificar se autokey está instalado
if ! command -v autokey-gtk > /dev/null 2>&1 && ! command -v autokey-qt > /dev/null 2>&1; then
    echo "⚠️  Autokey não está instalado"
    echo "💡 Instalando..."
    sudo apt install -y autokey-gtk > /dev/null 2>&1 || {
        echo "   ✗ Erro ao instalar autokey"
        echo "   💡 Tente manualmente: sudo apt install autokey-gtk"
        exit 1
    }
fi

echo "✓ Autokey instalado"

# Criar diretório de scripts do autokey
echo ""
echo "📝 Criando scripts do Autokey..."
AUTOKEY_DIR="$HOME/.config/autokey"
mkdir -p "$AUTOKEY_DIR/data"

# Criar script para Ctrl+C
cat > "$AUTOKEY_DIR/data/Ctrl+C.py" << 'EOF'
# Autokey script para Ctrl+C
import subprocess
import os

# Obter texto selecionado (primary selection)
text = os.popen('xclip -selection primary -o 2>/dev/null').read()
if text:
    # Copiar para clipboard
    p = subprocess.Popen(['xclip', '-selection', 'clipboard', '-i'], stdin=subprocess.PIPE)
    p.communicate(input=text.encode())
    p.wait()
EOF

# Criar script para Ctrl+V
cat > "$AUTOKEY_DIR/data/Ctrl+V.py" << 'EOF'
# Autokey script para Ctrl+V
import subprocess
import os

# Obter texto do clipboard
text = os.popen('xclip -selection clipboard -o 2>/dev/null').read()
if text:
    # Colar usando xdotool
    p = subprocess.Popen(['xdotool', 'type', '--clearmodifiers', '--file', '-'], stdin=subprocess.PIPE)
    p.communicate(input=text.encode())
    p.wait()
EOF

chmod +x "$AUTOKEY_DIR/data/Ctrl+C.py" "$AUTOKEY_DIR/data/Ctrl+V.py"

echo "   ✓ Scripts criados em $AUTOKEY_DIR/data/"

echo ""
echo "======================================"
echo "✅ Scripts criados!"
echo "======================================"
echo ""
echo "📋 PRÓXIMOS PASSOS:"
echo ""
echo "1. Inicie o Autokey:"
echo "   autokey-gtk &"
echo ""
echo "2. Configure os atalhos:"
echo "   • Abra o Autokey"
echo "   • Vá em 'Window' > 'Preferences' > 'Hotkeys'"
echo "   • Adicione atalho 'Ctrl+C' apontando para o script 'Ctrl+C.py'"
echo "   • Adicione atalho 'Ctrl+V' apontando para o script 'Ctrl+V.py'"
echo ""
echo "💡 OU, use os atalhos que já funcionam:"
echo "   • Ctrl+Insert = Copiar"
echo "   • Shift+Insert = Colar"
echo ""

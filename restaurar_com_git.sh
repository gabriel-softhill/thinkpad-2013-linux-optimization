#!/bin/bash
#
# Restaura configuração usando git (mais robusto)
# Permite restaurar versões específicas com git checkout
#

cd ~/softhill

echo "🔄 RESTAURANDO COM GIT"
echo "======================"
echo ""

# Verificar se git está inicializado
if [ ! -d .git ]; then
    echo "❌ Git não inicializado"
    echo "   Execute: git init"
    exit 1
fi

# Ver histórico
echo "1. Versões disponíveis:"
git log --oneline xbindkeysrc.funcionando 2>/dev/null | head -5
if [ $? -ne 0 ]; then
    echo "   ⚠️  Nenhuma versão versionada ainda"
    echo "   Execute: ./versionar_configuracao.sh quando estiver funcionando"
    exit 1
fi

echo ""
echo "2. Qual versão restaurar?"
echo "   [Enter] = última versão (HEAD)"
echo "   [N] = N commits atrás (ex: 1, 2, 3...)"
echo ""
read -p "   Escolha: " RESPOSTA

# Restaurar versão
if [ -z "$RESPOSTA" ]; then
    # Última versão
    echo "3. Restaurando última versão (HEAD)..."
    git checkout HEAD -- xbindkeysrc.funcionando 2>/dev/null
else
    # Versão específica
    echo "3. Restaurando versão $RESPOSTA commits atrás..."
    git checkout HEAD~$RESPOSTA -- xbindkeysrc.funcionando 2>/dev/null
fi

if [ $? -eq 0 ] && [ -f xbindkeysrc.funcionando ]; then
    echo "   ✓ Versão restaurada do git"
else
    echo "   ✗ Erro ao restaurar do git"
    exit 1
fi

# Parar xbindkeys atual
echo "4. Parando xbindkeys atual..."
killall xbindkeys 2>/dev/null || true
sleep 2

# Copiar para ~/.xbindkeysrc
echo "5. Aplicando configuração..."
cp xbindkeysrc.funcionando ~/.xbindkeysrc
echo "   ✓ ~/.xbindkeysrc atualizado"

# Iniciar xbindkeys
echo "6. Iniciando xbindkeys..."
xbindkeys -f ~/.xbindkeysrc > /tmp/xbindkeys_restaurado.log 2>&1 &
sleep 3

if pgrep xbindkeys > /dev/null; then
    echo "   ✓ xbindkeys iniciado (PID: $(pgrep xbindkeys))"
    echo ""
    echo "✅ CONFIGURAÇÃO RESTAURADA COM GIT!"
    echo ""
    echo "🧪 TESTE AGORA:"
    echo "   Ctrl+X, Ctrl+C, Ctrl+V devem funcionar"
else
    echo "   ✗ Erro ao iniciar xbindkeys"
    cat /tmp/xbindkeys_restaurado.log | tail -5
    exit 1
fi
echo ""

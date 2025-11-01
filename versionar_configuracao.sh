#!/bin/bash
#
# Versiona a configuração ~/.xbindkeysrc quando estiver funcionando
# Permite restaurar facilmente com git reset
#

cd ~/softhill

echo "📦 VERSIONANDO CONFIGURAÇÃO"
echo "=========================="
echo ""

# Copiar .xbindkeysrc para o repositório
if [ -f ~/.xbindkeysrc ]; then
    cp ~/.xbindkeysrc ./xbindkeysrc.funcionando
    echo "✅ ~/.xbindkeysrc copiado para ./xbindkeysrc.funcionando"
else
    echo "❌ ~/.xbindkeysrc não existe"
    exit 1
fi

# Adicionar ao git
git add xbindkeysrc.funcionando .gitignore
git add *.sh 2>/dev/null || true

# Commit (apenas se houver mudanças)
if git diff --staged --quiet; then
    echo "⚠️  Nenhuma mudança para commitar"
else
    MENSAGEM="Configuração funcionando - $(date '+%Y-%m-%d %H:%M:%S')"
    git commit -m "$MENSAGEM" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        echo "✅ Commit criado: $MENSAGEM"
    else
        echo "⚠️  Erro ao criar commit"
    fi
fi

echo ""
echo "📋 Status atual:"
git log --oneline -3 2>/dev/null || echo "   (sem histórico ainda)"

echo ""
echo "✅ CONFIGURAÇÃO VERSIONADA!"
echo ""
echo "📋 Para restaurar quando parar de funcionar:"
echo "   git checkout HEAD -- xbindkeysrc.funcionando"
echo "   cp xbindkeysrc.funcionando ~/.xbindkeysrc"
echo "   killall xbindkeys; xbindkeys -f ~/.xbindkeysrc &"
echo ""

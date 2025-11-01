#!/bin/bash
#
# Script para facilitar envio ao GitHub
#

echo "🚀 ENVIAR PARA GITHUB"
echo "===================="
echo ""

cd ~/softhill

# Verificar se já tem remote
if git remote -v > /dev/null 2>&1; then
    echo "📋 Remote configurado:"
    git remote -v
    echo ""
    read -p "Deseja usar este remote? (s/n): " RESPOSTA
    if [ "$RESPOSTA" != "s" ]; then
        read -p "Digite a URL do repositório GitHub: " URL
        if [ -n "$URL" ]; then
            git remote remove origin 2>/dev/null || true
            git remote add origin "$URL"
            echo "✅ Remote configurado: $URL"
        fi
    fi
else
    read -p "Digite a URL do repositório GitHub: " URL
    if [ -n "$URL" ]; then
        git remote add origin "$URL"
        echo "✅ Remote configurado: $URL"
    else
        echo "❌ URL não fornecida"
        exit 1
    fi
fi

echo ""
echo "📤 Enviando para GitHub..."
echo ""

# Fazer push
git branch -M main 2>/dev/null || true
git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Repositório enviado com sucesso!"
    echo ""
    echo "🔗 Verifique em:"
    git remote get-url origin 2>/dev/null | sed 's|git@github.com:|https://github.com/|' | sed 's|\.git$||' | sed 's|:|/|'
else
    echo ""
    echo "❌ Erro ao enviar"
    echo "💡 Verifique se o repositório existe no GitHub e se você tem permissão"
fi

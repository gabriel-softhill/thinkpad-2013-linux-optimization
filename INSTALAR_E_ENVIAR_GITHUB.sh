#!/bin/bash
#
# Instala GitHub CLI, faz login e cria repositório
#

echo "🚀 INSTALAR E ENVIAR PARA GITHUB"
echo "================================="
echo ""

cd ~/softhill

# Nome do repositório
REPO_NAME="thinkpad-2013-linux-optimization"

# 1. Instalar GitHub CLI
echo "1. Verificando GitHub CLI..."
if ! command -v gh > /dev/null 2>&1; then
    echo "   📦 GitHub CLI não está instalado"
    echo "   💡 Para instalar, execute: sudo apt update && sudo apt install -y gh"
    echo ""
    read -p "   Deseja instalar agora? (s/n): " RESPOSTA
    if [ "$RESPOSTA" = "s" ]; then
        sudo apt update
        sudo apt install -y gh
        if [ $? -eq 0 ]; then
            echo "   ✅ GitHub CLI instalado"
        else
            echo "   ❌ Erro ao instalar"
            exit 1
        fi
    else
        echo "   ⚠️  Instale manualmente e execute este script novamente"
        exit 1
    fi
else
    echo "   ✅ GitHub CLI já instalado"
fi

echo ""
echo "2. Verificando login no GitHub..."
if gh auth status > /dev/null 2>&1; then
    echo "   ✅ Já está logado no GitHub"
    gh auth status | head -3
else
    echo "   📝 Fazendo login no GitHub..."
    echo "   Por favor, siga as instruções na tela"
    gh auth login
    if [ $? -ne 0 ]; then
        echo "   ❌ Erro ao fazer login"
        exit 1
    fi
fi

echo ""
echo "3. Criando repositório no GitHub..."
echo "   📝 Nome: $REPO_NAME"
echo "   📋 Descrição: Scripts de otimização e configuração para ThinkPad 2013 rodando Linux"
echo ""

# Verificar se já tem remote
if git remote get-url origin > /dev/null 2>&1; then
    echo "   ⚠️  Já existe um remote 'origin':"
    git remote get-url origin
    echo ""
    read -p "   Deseja remover e recriar? (s/n): " RESPOSTA
    if [ "$RESPOSTA" = "s" ]; then
        git remote remove origin
        echo "   ✅ Remote removido"
    else
        echo "   ✅ Mantendo remote existente"
        echo ""
        echo "   Para enviar, execute: git push -u origin main"
        exit 0
    fi
fi

# Criar repositório
echo "   🚀 Criando e enviando repositório..."
gh repo create "$REPO_NAME" \
    --public \
    --description "Scripts de otimização e configuração para ThinkPad 2013 rodando Linux" \
    --source=. \
    --remote=origin \
    --push

if [ $? -eq 0 ]; then
    echo ""
    echo "======================================"
    echo "✅ REPOSITÓRIO CRIADO E ENVIADO!"
    echo "======================================"
    echo ""
    echo "🔗 URL do repositório:"
    REPO_URL=$(gh repo view --json urlWithOwner --jq -r .urlWithOwner 2>/dev/null)
    if [ -n "$REPO_URL" ]; then
        echo "   https://github.com/$REPO_URL"
    else
        USER=$(gh api user --jq .login 2>/dev/null)
        echo "   https://github.com/$USER/$REPO_NAME"
    fi
    echo ""
    echo "✅ Tudo pronto!"
else
    echo ""
    echo "❌ Erro ao criar repositório"
    echo "💡 Tente criar manualmente no GitHub e depois:"
    echo "   git remote add origin <URL>"
    echo "   git push -u origin main"
    exit 1
fi

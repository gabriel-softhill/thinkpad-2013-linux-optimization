#!/bin/bash
#
# Teste completo de todos os scripts e configurações
#

echo "🧪 TESTE COMPLETO DO SISTEMA"
echo "==========================="
echo ""

cd ~/softhill

# Contadores
TESTES_PASSARAM=0
TESTES_FALHARAM=0

# Função para testar
testar() {
    NOME="$1"
    COMANDO="$2"
    
    echo "📋 Testando: $NOME"
    if eval "$COMANDO" > /dev/null 2>&1; then
        echo "   ✅ PASSOU"
        TESTES_PASSARAM=$((TESTES_PASSARAM + 1))
        return 0
    else
        echo "   ❌ FALHOU"
        TESTES_FALHARAM=$((TESTES_FALHARAM + 1))
        return 1
    fi
}

echo "=== 1. SCRIPTS DE SISTEMA ==="
echo ""

# Testar scripts de sistema
testar "otimizar_sistema.sh existe" "test -f otimizar_sistema.sh"
testar "configurar_permanente.sh existe" "test -f configurar_permanente.sh"
testar "desabilitar_servicos.sh existe" "test -f desabilitar_servicos.sh"
testar "monitorar_recursos.sh existe" "test -f monitorar_recursos.sh"

echo ""
echo "=== 2. SCRIPTS DE VERSIONAMENTO ==="
echo ""

# Testar scripts de versionamento
testar "versionar_configuracao.sh existe" "test -f versionar_configuracao.sh"
testar "versionar_configuracao_simples.sh existe" "test -f versionar_configuracao_simples.sh"
testar "restaurar_configuracao.sh existe" "test -f restaurar_configuracao.sh"

echo ""
echo "=== 3. SCRIPTS DE CORREÇÃO ==="
echo ""

# Testar scripts de correção
testar "corrigir_touchpad_teclado.sh existe" "test -f corrigir_touchpad_teclado.sh"

echo ""
echo "=== 4. CONFIGURAÇÃO ==="
echo ""

# Testar configuração
testar "xbindkeysrc.funcionando existe" "test -f xbindkeysrc.funcionando"
testar "~/.xbindkeysrc existe" "test -f ~/.xbindkeysrc"

# Comparar configurações
if [ -f xbindkeysrc.funcionando ] && [ -f ~/.xbindkeysrc ]; then
    if diff -q xbindkeysrc.funcionando ~/.xbindkeysrc > /dev/null 2>&1; then
        echo "📋 Configurações sincronizadas:"
        echo "   ✅ xbindkeysrc.funcionando == ~/.xbindkeysrc"
        TESTES_PASSARAM=$((TESTES_PASSARAM + 1))
    else
        echo "📋 Configurações diferentes:"
        echo "   ⚠️  xbindkeysrc.funcionando != ~/.xbindkeysrc"
        TESTES_FALHARAM=$((TESTES_FALHARAM + 1))
    fi
fi

echo ""
echo "=== 5. PROCESSOS DO SISTEMA ==="
echo ""

# Testar xbindkeys
if pgrep xbindkeys > /dev/null; then
    PID=$(pgrep xbindkeys | head -1)
    COUNT=$(pgrep xbindkeys | wc -l)
    echo "📋 xbindkeys:"
    echo "   ✅ Rodando (PID: $PID)"
    if [ "$COUNT" -eq 1 ]; then
        echo "   ✅ Apenas 1 processo (sem conflitos)"
        TESTES_PASSARAM=$((TESTES_PASSARAM + 1))
    else
        echo "   ⚠️  $COUNT processos rodando (pode haver conflitos)"
        TESTES_FALHARAM=$((TESTES_FALHARAM + 1))
    fi
else
    echo "📋 xbindkeys:"
    echo "   ❌ NÃO está rodando"
    TESTES_FALHARAM=$((TESTES_FALHARAM + 1))
fi

echo ""
echo "=== 6. DEPENDÊNCIAS ==="
echo ""

# Testar dependências
testar "xbindkeys instalado" "command -v xbindkeys"
testar "xclip instalado" "command -v xclip"
testar "xdotool instalado" "command -v xdotool"

echo ""
echo "=== 7. GIT ==="
echo ""

# Testar git
testar "Git inicializado" "test -d .git"
if [ -d .git ]; then
    testar "Git configurado" "git config user.name > /dev/null 2>&1"
    
    # Verificar commits
    COMMITS=$(git log --oneline 2>/dev/null | wc -l)
    echo "📋 Git:"
    echo "   ✅ $COMMITS commit(s) no histórico"
fi

echo ""
echo "=== 8. ATALHOS DE TECLADO (TESTE MANUAL) ==="
echo ""
echo "🧪 TESTE MANUAL - Por favor, teste os seguintes atalhos:"
echo ""
echo "   1. Abra um editor de texto (Mousepad)"
echo "   2. Digite algum texto"
echo "   3. Selecione o texto"
echo "   4. Teste cada atalho:"
echo "      • Ctrl+Insert = Copiar"
echo "      • Shift+Insert = Colar"
echo ""
echo "   ⚠️  Para testar, você precisa fazer manualmente"
echo "   (Não podemos testar atalhos de teclado automaticamente)"
echo ""

echo ""
echo "=== 9. DOCUMENTAÇÃO ==="
echo ""

# Testar documentação
testar "README.md existe" "test -f README.md"
testar "README_GIT.md existe" "test -f README_GIT.md"
testar "RESUMO_VERSIONAMENTO.md existe" "test -f RESUMO_VERSIONAMENTO.md"
testar "ESTADO_ATUAL_FUNCIONANDO.md existe" "test -f ESTADO_ATUAL_FUNCIONANDO.md"

echo ""
echo "======================================"
echo "✅ RESUMO DOS TESTES"
echo "======================================"
echo ""
echo "📊 Resultados:"
echo "   • Testes que passaram: $TESTES_PASSARAM"
echo "   • Testes que falharam: $TESTES_FALHARAM"
echo "   • Total de testes: $((TESTES_PASSARAM + TESTES_FALHARAM))"
echo ""

if [ $TESTES_FALHARAM -eq 0 ]; then
    echo "🎉 TODOS OS TESTES PASSARAM!"
    echo "✅ Sistema está funcionando corretamente!"
    exit 0
else
    echo "⚠️  Alguns testes falharam"
    echo "💡 Verifique os itens marcados com ❌ acima"
    exit 1
fi

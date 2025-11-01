#!/bin/bash
#
# Limpa o repositório mantendo apenas arquivos essenciais
#

echo "🧹 LIMPANDO REPOSITÓRIO"
echo "======================="
echo ""

# Arquivos essenciais para manter
ESSENCIAIS=(
    # Scripts principais do sistema
    "otimizar_sistema.sh"
    "configurar_permanente.sh"
    "desabilitar_servicos.sh"
    "monitorar_recursos.sh"
    
    # Scripts de versionamento
    "versionar_configuracao.sh"
    "versionar_configuracao_simples.sh"
    "restaurar_configuracao.sh"
    
    # Scripts de correção essenciais
    "corrigir_touchpad_teclado.sh"
    
    # Configuração funcionando
    "xbindkeysrc.funcionando"
    
    # Documentação
    "README.md"
    "README_GIT.md"
    "RESUMO_VERSIONAMENTO.md"
    "ESTADO_ATUAL_FUNCIONANDO.md"
    
    # Git
    ".gitignore"
)

# Criar backup antes de limpar
echo "1. Criando backup..."
mkdir -p backups_old
cp -r *.sh backups_old/ 2>/dev/null || true
echo "   ✓ Backup criado em backups_old/"

# Contar arquivos antes
ARQUIVOS_ANTES=$(ls -1 *.sh *.md 2>/dev/null | wc -l)

echo ""
echo "2. Removendo arquivos desnecessários..."

# Listar todos os arquivos .sh e .md
for arquivo in *.sh *.md; do
    [ -f "$arquivo" ] || continue
    
    # Verificar se é essencial
    ESSENCIAL=0
    for ess in "${ESSENCIAIS[@]}"; do
        if [ "$arquivo" = "$ess" ]; then
            ESSENCIAL=1
            break
        fi
    done
    
    if [ $ESSENCIAL -eq 0 ]; then
        echo "   🗑️  Removendo: $arquivo"
        rm -f "$arquivo"
    else
        echo "   ✅ Mantendo: $arquivo"
    fi
done

echo ""
echo "3. Limpando diretórios temporários..."
rm -rf backups/ 2>/dev/null || true

echo ""
echo "======================================"
echo "✅ LIMPEZA CONCLUÍDA!"
echo "======================================"
echo ""
echo "📊 Estatísticas:"
echo "   • Arquivos antes: $ARQUIVOS_ANTES"
echo "   • Arquivos mantidos: ${#ESSENCIAIS[@]}"
echo "   • Backup criado em: backups_old/"
echo ""
echo "📋 Arquivos mantidos:"
for ess in "${ESSENCIAIS[@]}"; do
    if [ -f "$ess" ]; then
        echo "   ✅ $ess"
    fi
done
echo ""

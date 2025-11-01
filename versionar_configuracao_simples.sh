#!/bin/bash
#
# Versiona a configuração ~/.xbindkeysrc (versão simples sem git)
# Cria backup timestampado quando estiver funcionando
#

cd ~/softhill

echo "📦 VERSIONANDO CONFIGURAÇÃO (Simples)"
echo "===================================="
echo ""

# Criar diretório de backups se não existir
mkdir -p backups
echo "✅ Diretório de backups criado"

# Copiar .xbindkeysrc para backup timestampado
if [ -f ~/.xbindkeysrc ]; then
    TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
    BACKUP_FILE="backups/xbindkeysrc_${TIMESTAMP}.funcionando"
    cp ~/.xbindkeysrc "$BACKUP_FILE"
    echo "✅ ~/.xbindkeysrc copiado para: $BACKUP_FILE"
    
    # Também criar link para "última versão funcionando"
    cp ~/.xbindkeysrc ./xbindkeysrc.funcionando
    echo "✅ Link atualizado: xbindkeysrc.funcionando -> versão atual"
else
    echo "❌ ~/.xbindkeysrc não existe"
    exit 1
fi

echo ""
echo "✅ CONFIGURAÇÃO VERSIONADA!"
echo ""
echo "📋 Backups criados:"
ls -lh backups/xbindkeysrc_*.funcionando 2>/dev/null | tail -5 || echo "   (sem backups ainda)"
echo ""
echo "📋 Para restaurar:"
echo "   ./restaurar_configuracao.sh"
echo ""

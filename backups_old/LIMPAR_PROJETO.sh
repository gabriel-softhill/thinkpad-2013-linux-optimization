#!/bin/bash
#
# LIMPA o projeto - remove scripts de teste e mantém apenas o essencial
#

echo "🧹 LIMPANDO PROJETO"
echo "==================="
echo ""

# Listar arquivos de teste/diagnóstico
echo "📋 Arquivos de teste/diagnóstico que podem ser removidos:"
echo ""
echo "Arquivos para manter (essenciais):"
echo "  ✓ RESTAURAR_TUDO.sh - Restaura atalhos"
echo "  ✓ recuperar_atalhos.sh - Recupera rapidamente"
echo "  ✓ configurar_estavel.sh - Configura estável"
echo "  ✓ README.md - Documentação"
echo ""
echo "Arquivos que podem ser removidos (testes):"
echo "  • testar_*.sh"
echo "  • teste_*.sh"
echo "  • monitorar_*.sh"
echo "  • capturar_*.sh"
echo "  • diagnosticar_*.sh"
echo "  • investigar_*.sh"
echo "  • corrigir_*.sh (vários)"
echo "  • solucao_*.sh (vários)"
echo "  • forcar_*.sh"
echo ""

read -p "Deseja remover arquivos de teste? (s/N): " -n 1 -r
echo

if [[ $REPLY =~ ^[Ss]$ ]]; then
    echo ""
    echo "🗑️  Removendo arquivos de teste..."
    
    # Arquivos para remover
    rm -f testar_*.sh teste_*.sh monitorar_*.sh capturar_*.sh 2>/dev/null
    rm -f diagnosticar_*.sh investigar_*.sh corrigir_*.sh 2>/dev/null
    rm -f solucao_*.sh forcar_*.sh 2>/dev/null
    rm -f verificar_*.sh ajudar_*.sh configurar_teclado*.sh 2>/dev/null
    rm -f testar_xbindkeys_direto.sh corrigir_clipboard*.sh 2>/dev/null
    
    echo "   ✓ Arquivos de teste removidos"
else
    echo "   ⊘ Arquivos mantidos"
fi

echo ""
echo "✅ PROJETO LIMPO!"
echo ""
echo "📋 Arquivos ESSENCIAIS mantidos:"
echo "   • RESTAURAR_TUDO.sh - Restaura tudo"
echo "   • recuperar_atalhos.sh - Recupera rapidamente"
echo "   • configurar_estavel.sh - Configuração estável"
echo "   • README.md - Documentação"
echo ""
echo "💡 Para restaurar atalhos:"
echo "   ./RESTAURAR_TUDO.sh"
echo ""

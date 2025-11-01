#!/bin/bash
#
# Desabilita serviços desnecessários para ThinkPad 2013
# Reduz uso de CPU e memória
#

set -e

echo "🔧 Desabilitando serviços desnecessários..."

# Verificar se está rodando como root
if [ "$EUID" -ne 0 ]; then 
    echo "⚠️  Este script precisa ser executado como root (use sudo)"
    exit 1
fi

# Lista de serviços que podem ser desabilitados (opcional)
# CUIDADO: Alguns podem ser importantes para seu uso específico

SERVICES_TO_DISABLE=(
    "bluetooth.service"           # Bluetooth (desative se não usar)
    "cups.service"                 # Impressora (desative se não usar)
    "avahi-daemon.service"         # Network discovery
    "rsync.service"                # Rsync (se não usar como servidor)
    "snapd.service"                # Snap (se não usar snaps)
)

# Serviços que devem ser configurados como on-demand
SERVICES_ON_DEMAND=(
    "NetworkManager-wait-online.service"
    "systemd-resolved.service"
)

DISABLED=0
SKIPPED=0

for service in "${SERVICES_TO_DISABLE[@]}"; do
    if systemctl list-unit-files | grep -q "^${service}"; then
        if systemctl is-enabled "${service}" > /dev/null 2>&1; then
            read -p "   Desabilitar ${service}? (s/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Ss]$ ]]; then
                systemctl stop "${service}" 2>/dev/null || true
                systemctl disable "${service}" 2>/dev/null || true
                echo "   ✓ ${service} desabilitado"
                ((DISABLED++))
            else
                echo "   ⊘ ${service} mantido"
                ((SKIPPED++))
            fi
        else
            echo "   ○ ${service} já está desabilitado"
        fi
    else
        echo "   - ${service} não encontrado"
    fi
done

# Configurar serviços on-demand
for service in "${SERVICES_ON_DEMAND[@]}"; do
    if systemctl list-unit-files | grep -q "^${service}"; then
        systemctl enable "${service}" 2>/dev/null || true
        echo "   ⚙️  ${service} configurado"
    fi
done

echo ""
echo "✅ Processo concluído!"
echo "   Serviços desabilitados: ${DISABLED}"
echo "   Serviços mantidos: ${SKIPPED}"
echo ""
echo "💡 Dica: Use 'systemctl list-unit-files --type=service --state=enabled'"
echo "   para ver todos os serviços habilitados"
echo ""

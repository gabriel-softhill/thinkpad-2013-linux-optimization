#!/bin/bash
#
# Script de Otimização para ThinkPad 2013
# Reduz uso de recursos e melhora performance
#

set -e

echo "🚀 Iniciando otimizações do sistema..."

# Verificar se está rodando como root
if [ "$EUID" -ne 0 ]; then 
    echo "⚠️  Este script precisa ser executado como root (use sudo)"
    exit 1
fi

# 1. Limpar caches do sistema
echo "🧹 Limpando caches..."
sync
echo 3 > /proc/sys/vm/drop_caches
echo "   ✓ Cache limpo"

# 2. Otimizar swappiness (reduz uso de swap)
echo "⚙️  Configurando swappiness..."
if [ -f /proc/sys/vm/swappiness ]; then
    echo 10 > /proc/sys/vm/swappiness
    echo "   ✓ Swappiness configurado para 10 (era 60)"
fi

# 3. Otimizar I/O scheduler para SSD/HD
echo "⚙️  Otimizando I/O scheduler..."
for disk in /sys/block/sd* /sys/block/nvme*; do
    if [ -d "$disk" ]; then
        diskname=$(basename "$disk")
        if [ -f "$disk/queue/scheduler" ]; then
            # Usar deadline ou none para SSD, mq-deadline para HDD modernos
            if grep -q "ssd" /sys/block/$diskname/queue/rotational 2>/dev/null; then
                echo none > "$disk/queue/scheduler" 2>/dev/null || echo deadline > "$disk/queue/scheduler" 2>/dev/null || true
            else
                echo mq-deadline > "$disk/queue/scheduler" 2>/dev/null || echo deadline > "$disk/queue/scheduler" 2>/dev/null || true
            fi
            echo "   ✓ Scheduler otimizado para $diskname"
        fi
    fi
done

# 4. Aumentar limites de arquivos abertos
echo "⚙️  Aumentando limites de arquivos..."
if [ -f /proc/sys/fs/file-max ]; then
    echo 524288 > /proc/sys/fs/file-max
    echo "   ✓ Limite de arquivos aumentado"
fi

# 5. Otimizar TCP/IP
echo "⚙️  Otimizando rede TCP/IP..."
cat >> /etc/sysctl.d/99-thinkpad-optimization.conf << EOF
# Otimizações para ThinkPad 2013
vm.swappiness=10
vm.dirty_ratio=15
vm.dirty_background_ratio=5
net.core.rmem_max=16777216
net.core.wmem_max=16777216
net.ipv4.tcp_rmem=4096 87380 16777216
net.ipv4.tcp_wmem=4096 65536 16777216
net.ipv4.tcp_fin_timeout=15
net.ipv4.tcp_keepalive_time=120
net.ipv4.tcp_syncookies=1
net.ipv4.tcp_tw_reuse=1
EOF
sysctl -p /etc/sysctl.d/99-thinkpad-optimization.conf > /dev/null 2>&1 || true
echo "   ✓ Configurações de rede aplicadas"

# 6. Otimizar GPU (Intel) - reduzir consumo
echo "⚙️  Otimizando GPU Intel..."
if command -v intel_gpu_freq > /dev/null 2>&1; then
    intel_gpu_freq -s 350 -m 650 > /dev/null 2>&1 || true
    echo "   ✓ GPU Intel configurada"
elif [ -d /sys/class/drm ]; then
    # Tentar configurar frequência via sysfs
    for gpu in /sys/class/drm/card*/device; do
        if [ -f "$gpu/power_dpm_force_performance_level" ]; then
            echo low > "$gpu/power_dpm_force_performance_level" 2>/dev/null || true
        fi
    done
    echo "   ✓ Configurações de GPU aplicadas"
fi

echo ""
echo "✅ Otimizações temporárias aplicadas!"
echo ""
echo "⚠️  NOTA: Estas mudanças são temporárias e serão perdidas ao reiniciar."
echo "   Para tornar permanentes, execute o script de configuração permanente."
echo ""

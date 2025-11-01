#!/bin/bash
#
# Configurações Permanentes para ThinkPad 2013
# Aplica otimizações que persistem após reinicialização
#

set -e

echo "🔧 Configurando otimizações permanentes..."

# Verificar se está rodando como root
if [ "$EUID" -ne 0 ]; then 
    echo "⚠️  Este script precisa ser executado como root (use sudo)"
    exit 1
fi

# 1. Criar arquivo sysctl permanente
echo "📝 Criando configurações sysctl permanentes..."
cat > /etc/sysctl.d/99-thinkpad-optimization.conf << 'EOF'
# Otimizações para ThinkPad 2013
# Reduz uso de memória e swap

# Swappiness reduzido para usar menos swap
vm.swappiness=10

# Dirty pages - reduz para melhorar responsividade
vm.dirty_ratio=15
vm.dirty_background_ratio=5

# Otimizações de rede TCP/IP
net.core.rmem_max=16777216
net.core.wmem_max=16777216
net.ipv4.tcp_rmem=4096 87380 16777216
net.ipv4.tcp_wmem=4096 65536 16777216
net.ipv4.tcp_fin_timeout=15
net.ipv4.tcp_keepalive_time=120
net.ipv4.tcp_syncookies=1
net.ipv4.tcp_tw_reuse=1

# Otimizações gerais
fs.file-max=524288
EOF
echo "   ✓ Arquivo sysctl criado"

# 2. Configurar limites de usuário
echo "📝 Configurando limites de sistema..."
if ! grep -q "# ThinkPad Optimization" /etc/security/limits.conf; then
    cat >> /etc/security/limits.conf << 'EOF'

# ThinkPad Optimization
* soft nofile 65536
* hard nofile 65536
* soft nproc 32768
* hard nproc 32768
EOF
    echo "   ✓ Limites de usuário configurados"
else
    echo "   ⚠️  Limites já configurados"
fi

# 3. Criar script de inicialização para I/O scheduler
echo "📝 Criando script de inicialização..."
cat > /etc/systemd/system/optimize-io-scheduler.service << 'EOF'
[Unit]
Description=Optimize I/O Scheduler for ThinkPad
After=local-fs.target

[Service]
Type=oneshot
ExecStart=/bin/bash -c 'for disk in /sys/block/sd* /sys/block/nvme*; do if [ -d "$disk" ] && [ -f "$disk/queue/scheduler" ]; then diskname=$(basename "$disk"); if [ -f /sys/block/$diskname/queue/rotational ]; then if [ $(cat /sys/block/$diskname/queue/rotational) -eq 0 ]; then echo none > "$disk/queue/scheduler" 2>/dev/null || echo deadline > "$disk/queue/scheduler" 2>/dev/null; else echo mq-deadline > "$disk/queue/scheduler" 2>/dev/null || echo deadline > "$disk/queue/scheduler" 2>/dev/null; fi; fi; fi; done'
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable optimize-io-scheduler.service > /dev/null 2>&1
echo "   ✓ Serviço de I/O scheduler criado e habilitado"

# 4. Criar perfil de economia de energia
echo "📝 Configurando perfil de economia de energia..."
if command -v tlp > /dev/null 2>&1; then
    echo "   ℹ️  TLP detectado - use 'sudo tlp start' para otimizações de energia"
else
    echo "   💡 Instale TLP para melhor economia de energia: sudo apt install tlp"
fi

# 5. Configurar CPU governor para performance balanceada
echo "📝 Configurando CPU governor..."
if [ -d /sys/devices/system/cpu/cpu0/cpufreq ]; then
    cat > /etc/systemd/system/set-cpu-governor.service << 'EOF'
[Unit]
Description=Set CPU Governor to ondemand
After=sysinit.target

[Service]
Type=oneshot
ExecStart=/bin/bash -c 'for cpu in /sys/devices/system/cpu/cpu*/cpufreq; do if [ -f "$cpu/scaling_governor" ]; then echo ondemand > "$cpu/scaling_governor" 2>/dev/null || echo powersave > "$cpu/scaling_governor" 2>/dev/null; fi; done'
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
    systemctl enable set-cpu-governor.service > /dev/null 2>&1
    echo "   ✓ Serviço de CPU governor criado"
else
    echo "   ⚠️  CPU frequency scaling não disponível"
fi

echo ""
echo "✅ Configurações permanentes aplicadas!"
echo ""
echo "📋 Próximos passos:"
echo "   1. Reinicie o sistema para aplicar todas as mudanças"
echo "   2. Execute 'sudo ./otimizar_sistema.sh' periodicamente"
echo "   3. Considere instalar TLP: sudo apt install tlp"
echo ""

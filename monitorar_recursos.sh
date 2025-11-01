#!/bin/bash
#
# Monitor de recursos para ThinkPad 2013
# Mostra uso de CPU, memória, temperatura e processos pesados
#

# Cores para output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

clear_screen() {
    clear
}

show_header() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "📊 Monitor de Recursos - ThinkPad 2013"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

show_cpu() {
    echo -e "${BLUE}🖥️  CPU${NC}"
    echo "   Uso: $(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1"%"}')"
    echo "   Governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo 'N/A')"
    echo "   Frequência: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq 2>/dev/null | awk '{printf "%.0f MHz", $1/1000}' || echo 'N/A')"
    echo ""
}

show_memory() {
    echo -e "${BLUE}💾 Memória${NC}"
    MEMINFO=$(free -h | grep "^Mem:")
    TOTAL=$(echo $MEMINFO | awk '{print $2}')
    USED=$(echo $MEMINFO | awk '{print $3}')
    FREE=$(echo $MEMINFO | awk '{print $4}')
    PERCENT=$(free | grep "^Mem:" | awk '{printf "%.1f", $3/$2 * 100.0}')
    
    if (( $(echo "$PERCENT > 80" | bc -l) )); then
        COLOR=$RED
    elif (( $(echo "$PERCENT > 60" | bc -l) )); then
        COLOR=$YELLOW
    else
        COLOR=$GREEN
    fi
    
    echo "   Total: $TOTAL | Usado: $USED | Livre: $FREE"
    echo -e "   Uso: ${COLOR}${PERCENT}%${NC}"
    
    # Swap
    SWAPINFO=$(free -h | grep "^Swap:")
    if [ -n "$SWAPINFO" ]; then
        SWAPUSED=$(echo $SWAPINFO | awk '{print $3}')
        echo "   Swap usado: $SWAPUSED"
    fi
    echo ""
}

show_temperature() {
    echo -e "${BLUE}🌡️  Temperatura${NC}"
    if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
        TEMP=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null | awk '{printf "%.1f", $1/1000}')
        if (( $(echo "$TEMP > 70" | bc -l) )); then
            COLOR=$RED
        elif (( $(echo "$TEMP > 60" | bc -l) )); then
            COLOR=$YELLOW
        else
            COLOR=$GREEN
        fi
        echo -e "   CPU: ${COLOR}${TEMP}°C${NC}"
    else
        echo "   N/A"
    fi
    
    # Temperatura do disco (se disponível)
    if command -v hddtemp > /dev/null 2>&1; then
        HDDTEMP=$(sudo hddtemp /dev/sda 2>/dev/null | grep -oP '\d+' | head -1 || echo "")
        if [ -n "$HDDTEMP" ]; then
            echo "   Disco: ${HDDTEMP}°C"
        fi
    fi
    echo ""
}

show_top_processes() {
    echo -e "${BLUE}🔝 Top 5 Processos (CPU)${NC}"
    ps aux --sort=-%cpu | head -6 | tail -5 | awk '{printf "   %-25s %5s%%\n", substr($11,1,25), $3}'
    echo ""
    
    echo -e "${BLUE}🔝 Top 5 Processos (Memória)${NC}"
    ps aux --sort=-%mem | head -6 | tail -5 | awk '{printf "   %-25s %5s%%\n", substr($11,1,25), $4}'
    echo ""
}

show_disk() {
    echo -e "${BLUE}💿 Disco${NC}"
    df -h / | tail -1 | awk '{printf "   Uso: %s / %s (%s)\n", $3, $2, $5}'
    echo ""
}

show_system_info() {
    echo -e "${BLUE}ℹ️  Sistema${NC}"
    echo "   Uptime: $(uptime -p 2>/dev/null || uptime | awk '{print $3,$4}' | sed 's/,//')"
    echo "   Load Average: $(uptime | awk -F'load average:' '{print $2}')"
    echo ""
}

# Modo interativo (atualiza a cada 2 segundos)
if [ "$1" = "-w" ] || [ "$1" = "--watch" ]; then
    while true; do
        clear_screen
        show_header
        show_cpu
        show_memory
        show_temperature
        show_disk
        show_top_processes
        show_system_info
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "Pressione Ctrl+C para sair"
        sleep 2
    done
else
    # Modo único
    show_header
    show_cpu
    show_memory
    show_temperature
    show_disk
    show_top_processes
    show_system_info
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "💡 Use './monitorar_recursos.sh -w' para modo watch (atualiza a cada 2s)"
    echo ""
fi

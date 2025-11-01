#!/bin/bash
# Reinicia componentes do XFCE que podem estar causando problemas
killall xfce4-panel 2>/dev/null || true
sleep 1
xfce4-panel -d &
echo "Painel XFCE reiniciado"

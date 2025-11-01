#!/bin/bash
# Remove atalhos que podem interferir com Ctrl+C/V
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>c" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>v" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>x" -r 2>/dev/null || true
echo "Atalhos customizados de Ctrl+C/V/X removidos (se existiam)"

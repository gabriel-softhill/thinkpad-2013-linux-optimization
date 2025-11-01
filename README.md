# Otimizações para ThinkPad 2013

Este repositório contém scripts e configurações para otimizar um ThinkPad de 2013 com Intel i7 4ª geração, tornando-o mais usável.

## 🚀 Scripts Disponíveis

### 1. `otimizar_sistema.sh`
Aplica otimizações temporárias no sistema (perdem-se ao reiniciar):
- Limpa caches de memória
- Reduz swappiness (uso de swap)
- Otimiza I/O scheduler para melhor performance
- Configura parâmetros de rede TCP/IP
- Otimiza GPU Intel

**Uso:**
```bash
sudo ./otimizar_sistema.sh
```

**Recomendação:** Execute periodicamente ou adicione ao crontab.

### 2. `configurar_permanente.sh`
Aplica configurações permanentes que persistem após reinicialização:
- Configurações sysctl (swappiness, dirty pages, etc.)
- Limites de sistema (arquivos abertos, processos)
- Serviços systemd para I/O scheduler e CPU governor
- Configurações de economia de energia

**Uso:**
```bash
sudo ./configurar_permanente.sh
```

**Importante:** Reinicie o sistema após executar este script.

### 3. `desabilitar_servicos.sh`
Desabilita serviços desnecessários para reduzir uso de recursos:
- Serviços opcionais (Bluetooth, impressora, etc.)
- Interativo - pergunta antes de desabilitar cada serviço

**Uso:**
```bash
sudo ./desabilitar_servicos.sh
```

### 4. `monitorar_recursos.sh`
Monitora uso de recursos em tempo real:
- CPU (uso, frequência, governor)
- Memória (RAM e swap)
- Temperatura
- Top processos consumindo CPU/memória
- Uso de disco

**Uso:**
```bash
# Execução única
./monitorar_recursos.sh

# Modo watch (atualiza a cada 2 segundos)
./monitorar_recursos.sh -w
```

### 5. `corrigir_touchpad_teclado.sh`
Corrige problemas de touchpad e teclado:
- Habilita tap-to-click (1 toque = clique esquerdo)
- Habilita drag lock (2 toques = segurar clique)
- Habilita middle emulation (3 toques = botão do meio)
- Habilita natural scrolling (rolagem invertida - estilo macOS: 2 dedos para cima = página rola para baixo)
- Cria autostart para aplicar na inicialização
- Cria configuração Xorg permanente

**Uso:**
```bash
./corrigir_touchpad_teclado.sh
```

**Importante:** As configurações são aplicadas imediatamente e também configuradas para persistir após reinicialização.

### 6. `corrigir_teclado_xfce.sh`
Corrige problemas específicos de teclado no XFCE:
- Habilita compositor (pode resolver problemas de teclado)
- Remove atalhos conflitantes (Ctrl+C/V)
- Verifica configurações de foco de janela
- Verifica layout do teclado

**Uso:**
```bash
./corrigir_teclado_xfce.sh
```

### 7. `verificar_atalhos_teclado.sh`
Verifica atalhos de teclado do XFCE que podem estar causando problemas:
- Lista atalhos relacionados a Ctrl+C/V e Shift
- Verifica configurações de seleção de texto
- Cria script para remover atalhos conflitantes

**Uso:**
```bash
./verificar_atalhos_teclado.sh
```

### 8. `corrigir_teclado_completo.sh`
Correção completa de problemas de teclado no XFCE:
- Habilita compositor (se disponível)
- Configura foco de janela
- Remove atalhos conflitantes
- Configura layout do teclado
- Configura repeat key e modmap
- Cria configuração permanente

**Uso:**
```bash
./corrigir_teclado_completo.sh
```

**Recomendação:** Execute este script se Ctrl+C/V e Shift+setas não funcionarem.

### 9. `corrigir_ctrl_shift.sh`
Correção específica para problemas com Ctrl+C/V e Shift+setas:
- Reseta modmap do teclado
- Verifica mapeamento de teclas especiais (Ctrl, Shift)
- Cria script de teste interativo

**Uso:**
```bash
./corrigir_ctrl_shift.sh
```

### 10. `diagnosticar_teclado.sh`
Diagnóstico completo de problemas de teclado:
- Detecta dispositivo de teclado
- Verifica layout e opções
- Verifica configurações do XFCE
- Lista plugins que podem interferir

**Uso:**
```bash
./diagnosticar_teclado.sh
```

### 11. `teste_ctrl_shift.sh`
Script interativo para testar Ctrl+C/V e Shift+setas:
- Instruções passo a passo de teste
- Verifica se o problema é específico de aplicativos

**Uso:**
```bash
./teste_ctrl_shift.sh
```

## 📋 Ordem Recomendada de Execução

1. **Primeiro**, corrija problemas de touchpad e teclado (se necessário):
   ```bash
   ./corrigir_touchpad_teclado.sh
   ./corrigir_teclado_xfce.sh
   ```
   **Nota:** Estes scripts corrigem problemas de:
   - Touchpad não clicando com toque
   - Drag lock não funcionando
   - Botão do meio não funcionando
   - Rolagem invertida (natural scrolling - estilo macOS)
   - Ctrl+C/V e Shift+setas não funcionando
   
   **Se o teclado ainda não funcionar**, execute também:
   ```bash
   ./corrigir_teclado_completo.sh
   ./corrigir_ctrl_shift.sh
   ```

2. **Depois**, configure as otimizações permanentes:
   ```bash
   sudo ./configurar_permanente.sh
   sudo reboot
   ```

3. **Então**, execute o script de otimização temporária:
   ```bash
   sudo ./otimizar_sistema.sh
   ```

4. **Opcional**, desabilite serviços desnecessários:
   ```bash
   sudo ./desabilitar_servicos.sh
   ```

5. **Monitore** os recursos para verificar melhorias:
   ```bash
   ./monitorar_recursos.sh -w
   ```

## 💡 Dicas Adicionais de Otimização

### Software Essencial

1. **TLP (Gerenciamento de Energia)**
   ```bash
   sudo apt install tlp
   sudo tlp start
   ```
   Configura automaticamente economia de energia para laptops.

2. **ZRAM (Swap Compressado)**
   ```bash
   sudo apt install zram-config
   ```
   Cria swap comprimido em memória - mais rápido que swap no disco.

3. **Preload (Cache Inteligente)**
   ```bash
   sudo apt install preload
   ```
   Pré-carrega aplicativos frequentemente usados na RAM.

### Ambiente Desktop Leve

Considere usar um ambiente desktop mais leve:
- **XFCE**: `sudo apt install xfce4`
- **LXQt**: `sudo apt install lxqt`
- **i3**: `sudo apt install i3`

### Navegador Leve

- **Firefox** com extensões de bloqueio de anúncios
- **Falkon** ou **qutebrowser** para uso mais leve
- Considere desabilitar plugins desnecessários

### Limpeza Regular

```bash
# Limpar pacotes desnecessários
sudo apt autoremove
sudo apt autoclean

# Limpar logs antigos
sudo journalctl --vacuum-time=3d

# Limpar cache do usuário
rm -rf ~/.cache/*
```

## 🔧 Configurações Manuais Adicionais

### 1. Desabilitar Efeitos Visuais

Se usar GNOME:
```bash
gsettings set org.gnome.desktop.interface enable-animations false
```

Se usar KDE, desabilite compositor:
- System Settings → Display and Monitor → Compositor

### 2. Reduzir Processos na Inicialização

```bash
# Ver processos que iniciam automaticamente
systemctl list-unit-files --type=service --state=enabled

# Desabilitar um serviço específico
sudo systemctl disable nome-do-servico.service
```

### 3. Configurar Swap

Se tiver pouca RAM (< 4GB), considere aumentar o swap:
```bash
# Ver swap atual
free -h

# Adicionar swap file (exemplo para 4GB)
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Tornar permanente
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

### 4. GPU Intel - Desabilitar Aceleração 3D (se não usar)

Se não precisar de aceleração 3D:
```bash
# Criar arquivo de configuração
sudo nano /etc/X11/xorg.conf.d/20-intel.conf

# Adicionar:
Section "Device"
    Identifier "Intel Graphics"
    Driver "intel"
    Option "AccelMethod" "none"
EndSection
```

## 📊 Verificação de Performance

Use o script de monitoramento para verificar melhorias:
```bash
./monitorar_recursos.sh -w
```

Métricas a observar:
- **CPU**: Deve estar em < 10% em idle
- **Memória**: Use swap apenas quando necessário
- **Temperatura**: Deve estar < 70°C em uso normal
- **Load Average**: Deve estar baixo (< número de cores CPU)

## ⚠️ Avisos

- Faça backup antes de aplicar mudanças significativas
- Teste cada script individualmente
- Alguns serviços podem ser necessários para seu uso específico
- Reinicie após aplicar configurações permanentes

## 🆘 Troubleshooting

### Sistema ficou lento após mudanças

1. Revise serviços desabilitados:
   ```bash
   systemctl list-unit-files --type=service --state=disabled
   ```

2. Reabilite serviços necessários:
   ```bash
   sudo systemctl enable nome-do-servico.service
   sudo systemctl start nome-do-servico.service
   ```

### Swap sendo usado excessivamente

1. Verifique uso de memória:
   ```bash
   free -h
   ```

2. Identifique processos consumindo memória:
   ```bash
   ps aux --sort=-%mem | head -10
   ```

3. Considere aumentar RAM ou ajustar aplicativos pesados.

## 📝 Licença

Estes scripts são fornecidos "como estão" sem garantias.

---

**Boa sorte com seu ThinkPad 2013!** 🚀

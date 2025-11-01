# ThinkPad 2013 - Otimização e Configuração

Projeto para otimizar e configurar ThinkPad 2013 rodando Linux, com foco em melhorias de performance, configuração de touchpad e atalhos de teclado.

## 🎯 Objetivo

Tornar um ThinkPad 2013 (hardware antigo) minimamente usável através de:
- Otimizações de sistema
- Configuração de touchpad
- Correção de atalhos de teclado
- Versionamento de configurações

## 📋 Funcionalidades

### Scripts de Sistema

- **`otimizar_sistema.sh`** - Aplica otimizações temporárias no sistema
- **`configurar_permanente.sh`** - Aplica configurações permanentes
- **`desabilitar_servicos.sh`** - Desabilita serviços desnecessários
- **`monitorar_recursos.sh`** - Monitora uso de recursos do sistema

### Scripts de Touchpad

- **`corrigir_touchpad_teclado.sh`** - Configura touchpad com tap-to-click, drag lock, middle emulation e natural scrolling

### Scripts de Versionamento

- **`versionar_configuracao.sh`** - Versiona configuração do xbindkeys quando está funcionando
- **`versionar_configuracao_simples.sh`** - Versão simplificada (sem git)
- **`restaurar_configuracao.sh`** - Restaura configuração que estava funcionando

### Testes

- **`testar_tudo.sh`** - Testa todos os scripts e configurações

## 🚀 Como Usar

### Instalação

```bash
git clone <url-do-repositorio>
cd softhill
```

### Configuração Inicial

1. **Otimizar sistema:**
```bash
./otimizar_sistema.sh
./configurar_permanente.sh
```

2. **Configurar touchpad:**
```bash
./corrigir_touchpad_teclado.sh
```

3. **Configurar atalhos de teclado:**
Os atalhos são configurados automaticamente via `xbindkeys`. Atalhos disponíveis:
- `Ctrl+Insert` = Copiar
- `Shift+Insert` = Colar

### Versionamento de Configurações

**Quando estiver funcionando:**
```bash
./versionar_configuracao.sh
```

**Quando parar de funcionar:**
```bash
./restaurar_configuracao.sh
```

### Testar Tudo

```bash
./testar_tudo.sh
```

## 📝 Requisitos

- Linux (testado em distribuições baseadas em Debian/Ubuntu)
- `xbindkeys` - Para atalhos de teclado
- `xclip` - Para manipulação de clipboard
- `xdotool` - Para simulação de teclado
- `git` - Para versionamento

## 📦 Instalação de Dependências

```bash
sudo apt install xbindkeys xclip xdotool git
```

## 🔧 Atalhos Configurados

- **Ctrl+Insert** = Copiar
- **Shift+Insert** = Colar

## 📚 Documentação Adicional

- **`README_GIT.md`** - Documentação sobre versionamento com git
- **`RESUMO_VERSIONAMENTO.md`** - Resumo do sistema de versionamento
- **`ESTADO_ATUAL_FUNCIONANDO.md`** - Estado atual da configuração

## ⚠️ Avisos

- Algumas otimizações podem requerer privilégios de root
- Faça backup antes de aplicar configurações permanentes
- Use o sistema de versionamento para poder restaurar configurações que funcionavam

## 📄 Licença

Este projeto é fornecido como está, sem garantias.

## 🤝 Contribuições

Sinta-se à vontade para fazer fork e melhorar este projeto para outros modelos de ThinkPad ou sistemas Linux.

## 📖 Histórico

Este projeto foi criado para resolver problemas específicos em um ThinkPad 2013:
- Touchpad não funcionava corretamente (tap-to-click, drag lock, middle emulation)
- Atalhos de teclado (Ctrl+C/V) não funcionavam
- Sistema lento devido a hardware antigo

## 🔗 Links Úteis

- [Documentação do xbindkeys](https://www.nongnu.org/xbindkeys/)
- [Documentação do libinput](https://wayland.freedesktop.org/libinput/doc/latest/)

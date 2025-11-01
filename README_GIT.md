# Versionamento da Configuração

## Como funciona

Este repositório versiona a configuração `~/.xbindkeysrc` quando está funcionando, permitindo restaurar facilmente quando parar.

## Comandos principais

### 1. Quando estiver funcionando - versionar:
```bash
./versionar_configuracao.sh
```
Isso copia `~/.xbindkeysrc` para `xbindkeysrc.funcionando` e faz commit no git.

### 2. Quando parar de funcionar - restaurar:
```bash
./restaurar_configuracao.sh
```
Isso restaura a versão que estava funcionando.

### 3. Ver histórico de versões:
```bash
git log --oneline xbindkeysrc.funcionando
```

### 4. Restaurar versão específica (mais controle):
```bash
# Ver versões disponíveis
git log --oneline xbindkeysrc.funcionando

# Restaurar versão específica (ex: 3 commits atrás)
git checkout HEAD~3 -- xbindkeysrc.funcionando
cp xbindkeysrc.funcionando ~/.xbindkeysrc
killall xbindkeys; xbindkeys -f ~/.xbindkeysrc &
```

## Arquivos importantes

- `xbindkeysrc.funcionando` - Versão da configuração que funciona
- `~/.xbindkeysrc` - Configuração ativa no sistema (gerado automaticamente)
- `restaurar_configuracao.sh` - Script para restaurar
- `versionar_configuracao.sh` - Script para versionar

## O que está sendo versionado

- `~/.xbindkeysrc` → `xbindkeysrc.funcionando` (quando funciona)
- Scripts `.sh` do projeto
- `.gitignore` (exclui logs e arquivos temporários)

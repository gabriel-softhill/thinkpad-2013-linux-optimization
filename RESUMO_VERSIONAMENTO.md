# Sistema de Versionamento da Configuração

## 📋 Explicação do que estamos fazendo

### PROBLEMA:
- Ctrl+C e Ctrl+V não funcionam no sistema
- O teclado funciona, mas esses atalhos são interceptados por algo

### SOLUÇÃO:
- Usamos `xbindkeys` para capturar Ctrl+C/V ANTES do sistema
- Redirecionamos para `xclip` (copiar) e `xdotool` (colar)
- Criamos `~/.xbindkeysrc` com os atalhos customizados

### O QUE ESTÁ ACONTECENDO:
- `xbindkeys` às vezes para de rodar
- Processos duplicados causam conflitos
- Precisamos reiniciar manualmente

### SOLUÇÃO COM VERSIONAMENTO:
- Versionar `~/.xbindkeysrc` quando estiver funcionando
- Criar backup timestampado
- Restaurar facilmente quando parar

---

## 🚀 Como usar

### 1. Quando estiver funcionando - fazer backup:
```bash
./versionar_configuracao_simples.sh
```
Isso cria um backup timestampado em `backups/xbindkeysrc_YYYYMMDD_HHMMSS.funcionando`

### 2. Quando parar de funcionar - restaurar:
```bash
./restaurar_configuracao.sh
```
Isso restaura a última versão que estava funcionando

### 3. Ver todos os backups:
```bash
ls -lh backups/
```

### 4. Restaurar backup específico:
```bash
# Ver backups disponíveis
ls backups/xbindkeysrc_*.funcionando

# Restaurar backup específico (exemplo)
cp backups/xbindkeysrc_20240101_120000.funcionando ~/.xbindkeysrc
killall xbindkeys; xbindkeys -f ~/.xbindkeysrc &
```

---

## 📁 Arquivos criados

- `backups/xbindkeysrc_*.funcionando` - Backups timestampados
- `xbindkeysrc.funcionando` - Link para última versão funcionando
- `~/.xbindkeysrc` - Configuração ativa no sistema (gerado automaticamente)
- `restaurar_configuracao.sh` - Script para restaurar
- `versionar_configuracao_simples.sh` - Script para versionar (sem git)

---

## ✅ Vantagens

1. **Simples**: Não precisa de git
2. **Timestampado**: Cada backup tem data/hora
3. **Rápido**: Restaurar é instantâneo
4. **Histórico**: Todos os backups ficam guardados

---

## 🔧 Instalar git (opcional)

Se quiser usar git também para versionamento mais robusto:
```bash
sudo apt install git
cd ~/softhill
git init
./versionar_configuracao.sh  # Versão com git
```

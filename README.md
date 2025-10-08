# n8n Workflow Versioning com Git

Este projeto implementa as melhores práticas para versionamento de workflows do n8n usando Git.

## 🏗️ Arquitetura

```
n8n/
├── docker-compose.yml          # Configuração do n8n
├── sync-workflows.sh          # Script de sincronização
├── cleanup.sh                 # Script de limpeza
├── workflows/                 # Workflows versionados
│   ├── Exemplo.json
│   └── test2.json
└── README.md                  # Este arquivo
```

## 🚀 Como Usar

### 1. Iniciar o n8n
```bash
docker-compose up -d
```

### 2. Sincronizar Workflows
```bash
./sync-workflows.sh
```

### 3. Limpeza (opcional)
```bash
./cleanup.sh
```

## 🔄 Fluxo de Trabalho

### Desenvolvimento Local
1. **Criar/editar workflows** no n8n (`http://localhost:5678`)
2. **Sincronizar**: `./sync-workflows.sh`
3. **Versionar**: `git add workflows/ && git commit -m "Update workflows"`

### Colaboração
1. **Puxar mudanças**: `git pull`
2. **Sincronizar**: `./sync-workflows.sh`
3. **Trabalhar** nos workflows
4. **Sincronizar**: `./sync-workflows.sh`
5. **Commitar**: `git add workflows/ && git commit -m "Update workflows"`

## ⚙️ Como Funciona

### Sincronização Inteligente
1. **Importa** workflows do diretório para o n8n
2. **Exporta** todos os workflows do n8n para diretório temporário
3. **Compara** arquivos e atualiza apenas os que mudaram
4. **Preserva** arquivos existentes que não foram modificados

### Vantagens
- ✅ **Não exclui** arquivos existentes
- ✅ **Atualiza** apenas arquivos modificados
- ✅ **Preserva** histórico do Git
- ✅ **Funciona** com `git pull` e `git push`
- ✅ **Nomes legíveis** para os arquivos

## 🛠️ Comandos Úteis

```bash
# Ver status dos workflows
git status workflows/

# Ver diferenças
git diff workflows/

# Reverter mudanças
git checkout -- workflows/

# Ver histórico
git log --oneline workflows/
```

## 📝 Notas Importantes

- **Credenciais** não são incluídas nos arquivos de workflow
- **Workflows ativos** são preservados no n8n
- **Arquivos temporários** são limpos automaticamente
- **Backup** é recomendado antes de grandes mudanças

## 🔧 Troubleshooting

### Container não responde
```bash
docker-compose restart
```

### Arquivos não sincronizam
```bash
./cleanup.sh
./sync-workflows.sh
```

### Conflitos de Git
```bash
git stash
git pull
git stash pop
./sync-workflows.sh
```

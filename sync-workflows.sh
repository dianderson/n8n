#!/bin/bash

# Script para sincronizar workflows entre n8n e o diretório do projeto
# Baseado nas melhores práticas de versionamento de workflows n8n
# Uso: ./sync-workflows.sh

CONTAINER_NAME="n8n"
WORKFLOWS_DIR="./workflows"
TEMP_DIR="./temp-sync"

echo "🔄 Sincronizando workflows entre n8n e o projeto..."
echo ""

# Cria diretório temporário se não existir
mkdir -p "$TEMP_DIR"

echo "📥 1. Importando workflows do diretório para o n8n..."

# Importa workflows do diretório para o n8n (apenas novos/atualizados)
docker exec -u node $CONTAINER_NAME sh -c "
  WORKFLOWS_DIR='/home/node/workflows'
  
  if [ -d \"\$WORKFLOWS_DIR\" ]; then
    echo 'Importando workflows do diretório para o n8n...'
    
    # Encontra e importa cada arquivo JSON
    find \"\$WORKFLOWS_DIR\" -name '*.json' -type f | while read file; do
      if [ -f \"\$file\" ]; then
        echo \"Importando workflow: \$(basename \$file)\"
        n8n import:workflow --input=\"\$file\"
      fi
    done
    
    echo 'Workflows importados com sucesso!'
  else
    echo 'Diretório de workflows não encontrado: \$WORKFLOWS_DIR'
  fi
"

echo ""
echo "📤 2. Exportando workflows do n8n para diretório temporário..."

# Exporta todos os workflows do n8n para diretório temporário
docker exec -u node $CONTAINER_NAME sh -c "
  TEMP_DIR='/home/node/temp-sync'
  
  # Cria diretório temporário
  mkdir -p \"\$TEMP_DIR\"
  
  # Limpa diretório temporário
  rm -f \"\$TEMP_DIR\"/*.json
  
  # Lista todos os workflows e exporta cada um com nome legível
  n8n list:workflow | while IFS='|' read -r id name; do
    if [ -n \"\$id\" ] && [ -n \"\$name\" ]; then
      echo \"Exportando workflow: \$name (ID: \$id)\"
      # Remove caracteres especiais do nome para criar nome de arquivo válido
      safe_name=\$(echo \"\$name\" | sed 's/[^a-zA-Z0-9_-]/_/g')
      n8n export:workflow --id=\"\$id\" --output=\"\$TEMP_DIR/\${safe_name}.json\"
    fi
  done
  
  echo 'Workflows exportados para diretório temporário!'
"

echo ""
echo "🔄 3. Sincronizando arquivos..."

# Sincroniza apenas arquivos que mudaram
docker exec -u node $CONTAINER_NAME sh -c "
  WORKFLOWS_DIR='/home/node/workflows'
  TEMP_DIR='/home/node/temp-sync'
  
  # Para cada arquivo no diretório temporário
  find \"\$TEMP_DIR\" -name '*.json' -type f | while read temp_file; do
    filename=\$(basename \"\$temp_file\")
    target_file=\"\$WORKFLOWS_DIR/\$filename\"
    
    # Se o arquivo não existe no diretório principal ou é diferente
    if [ ! -f \"\$target_file\" ] || ! cmp -s \"\$temp_file\" \"\$target_file\"; then
      echo \"Atualizando: \$filename\"
      cp \"\$temp_file\" \"\$target_file\"
    else
      echo \"Mantendo: \$filename (sem alterações)\"
    fi
  done
  
  # Remove diretório temporário
  rm -rf \"\$TEMP_DIR\"
"

echo ""
echo "✅ Sincronização concluída!"
echo "📁 Workflows sincronizados em: $WORKFLOWS_DIR"
echo ""
echo "💡 Próximos passos:"
echo "   - Verifique as mudanças: git status"
echo "   - Adicione ao Git: git add workflows/"
echo "   - Commit: git commit -m \"Update workflows\""
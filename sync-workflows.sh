#!/bin/bash

# Script para sincronizar workflows entre n8n e o diretório do projeto
# Uso: ./sync-workflows.sh

CONTAINER_NAME="n8n"
WORKFLOWS_DIR="./workflows"

echo "🔄 Sincronizando workflows do n8n para o projeto..."
echo ""

echo "📤 Exportando workflows do n8n para o diretório..."

# Executa a exportação diretamente no container
docker exec -u node $CONTAINER_NAME sh -c "
  WORKFLOWS_DIR='/home/node/workflows'
  
  if [ -d \"\$WORKFLOWS_DIR\" ]; then
    echo 'Diretório de workflows encontrado: \$WORKFLOWS_DIR'
    
    # Limpa arquivos antigos
    rm -f \"\$WORKFLOWS_DIR\"/*.json
    
    # Lista todos os workflows e exporta cada um com nome legível
    n8n list:workflow | while IFS='|' read -r id name; do
      if [ -n \"\$id\" ] && [ -n \"\$name\" ]; then
        echo \"Exportando workflow: \$name (ID: \$id)\"
        # Remove caracteres especiais do nome para criar nome de arquivo válido
        safe_name=\$(echo \"\$name\" | sed 's/[^a-zA-Z0-9_-]/_/g')
        n8n export:workflow --id=\"\$id\" --output=\"\$WORKFLOWS_DIR/\${safe_name}.json\"
      fi
    done
    
    echo 'Workflows exportados com sucesso para: \$WORKFLOWS_DIR'
  else
    echo 'Diretório de workflows não encontrado: \$WORKFLOWS_DIR'
  fi
"

echo ""
echo "✅ Workflows sincronizados com sucesso!"
echo "📁 Arquivos salvos em: $WORKFLOWS_DIR"
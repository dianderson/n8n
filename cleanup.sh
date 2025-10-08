#!/bin/bash

# Script para limpeza de arquivos temporários
# Uso: ./cleanup.sh

echo "🧹 Limpando arquivos temporários..."

# Remove diretório temporário se existir
if [ -d "./temp-sync" ]; then
    rm -rf "./temp-sync"
    echo "✅ Diretório temp-sync removido"
fi

# Remove arquivos temporários do container
docker exec -u node n8n sh -c "
  if [ -d '/home/node/temp-sync' ]; then
    rm -rf '/home/node/temp-sync'
    echo '✅ Diretório temporário do container removido'
  fi
" 2>/dev/null || echo "ℹ️  Container não está rodando"

echo "✅ Limpeza concluída!"

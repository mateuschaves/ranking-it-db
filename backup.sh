#!/bin/bash

# Script de backup do PostgreSQL
# Uso: ./backup.sh [nome_do_backup]

set -e

# Carrega variáveis do arquivo .env se existir
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
fi

# Configurações padrão
POSTGRES_DB=${POSTGRES_DB:-ranking_db}
POSTGRES_USER=${POSTGRES_USER:-ranking_user}
POSTGRES_PASSWORD=${POSTGRES_PASSWORD:-ranking_password}
CONTAINER_NAME=${CONTAINER_NAME:-ranking-it-postgres}
BACKUP_DIR=${BACKUP_DIR:-./backups}

# Cria diretório de backups se não existir
mkdir -p "$BACKUP_DIR"

# Nome do arquivo de backup
if [ -z "$1" ]; then
    BACKUP_NAME="backup_$(date +%Y%m%d_%H%M%S).sql"
else
    BACKUP_NAME="$1"
    # Adiciona extensão .sql se não tiver
    if [[ ! "$BACKUP_NAME" =~ \.sql$ ]]; then
        BACKUP_NAME="${BACKUP_NAME}.sql"
    fi
fi

BACKUP_PATH="$BACKUP_DIR/$BACKUP_NAME"

echo "🔄 Iniciando backup do banco de dados..."
echo "📦 Banco: $POSTGRES_DB"
echo "💾 Arquivo: $BACKUP_PATH"

# Verifica se o container está rodando
if ! docker ps | grep -q "$CONTAINER_NAME"; then
    echo "❌ Erro: Container $CONTAINER_NAME não está rodando!"
    exit 1
fi

# Executa o backup usando pg_dump
docker exec -e PGPASSWORD="$POSTGRES_PASSWORD" "$CONTAINER_NAME" \
    pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
    --clean --if-exists --create \
    > "$BACKUP_PATH"

# Comprime o backup
if command -v gzip &> /dev/null; then
    echo "📦 Comprimindo backup..."
    gzip -f "$BACKUP_PATH"
    BACKUP_PATH="${BACKUP_PATH}.gz"
    echo "✅ Backup comprimido salvo em: $BACKUP_PATH"
else
    echo "✅ Backup salvo em: $BACKUP_PATH"
fi

# Mostra o tamanho do arquivo
if [ -f "$BACKUP_PATH" ]; then
    FILE_SIZE=$(du -h "$BACKUP_PATH" | cut -f1)
    echo "📊 Tamanho do backup: $FILE_SIZE"
fi

echo "✨ Backup concluído com sucesso!"


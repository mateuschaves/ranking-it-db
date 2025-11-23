#!/bin/bash

# Script de restore do PostgreSQL
# Uso: ./restore.sh <arquivo_backup.sql> [nome_do_banco]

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

# Verifica se o arquivo de backup foi fornecido
if [ -z "$1" ]; then
    echo "❌ Erro: Você deve fornecer o arquivo de backup!"
    echo "Uso: ./restore.sh <arquivo_backup.sql> [nome_do_banco]"
    exit 1
fi

BACKUP_FILE="$1"

# Se o arquivo não tiver caminho completo, procura no diretório de backups
if [[ ! "$BACKUP_FILE" =~ ^/ ]]; then
    if [ -f "$BACKUP_DIR/$BACKUP_FILE" ]; then
        BACKUP_FILE="$BACKUP_DIR/$BACKUP_FILE"
    elif [ ! -f "$BACKUP_FILE" ]; then
        echo "❌ Erro: Arquivo de backup não encontrado: $BACKUP_FILE"
        exit 1
    fi
fi

# Nome do banco de dados (usa o segundo argumento ou o padrão)
TARGET_DB=${2:-$POSTGRES_DB}

echo "🔄 Iniciando restore do banco de dados..."
echo "📦 Banco de destino: $TARGET_DB"
echo "📁 Arquivo: $BACKUP_FILE"

# Verifica se o container está rodando
if ! docker ps | grep -q "$CONTAINER_NAME"; then
    echo "❌ Erro: Container $CONTAINER_NAME não está rodando!"
    exit 1
fi

# Verifica se o arquivo existe
if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ Erro: Arquivo de backup não encontrado: $BACKUP_FILE"
    exit 1
fi

# Confirmação
read -p "⚠️  ATENÇÃO: Isso irá sobrescrever o banco de dados $TARGET_DB. Continuar? (s/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Ss]$ ]]; then
    echo "❌ Restore cancelado."
    exit 1
fi

# Detecta se o arquivo está comprimido
if [[ "$BACKUP_FILE" =~ \.gz$ ]]; then
    echo "📦 Descomprimindo backup..."
    if command -v gunzip &> /dev/null; then
        TEMP_FILE=$(mktemp)
        gunzip -c "$BACKUP_FILE" > "$TEMP_FILE"
        BACKUP_FILE="$TEMP_FILE"
    else
        echo "❌ Erro: gzip não encontrado. Não é possível descomprimir o backup."
        exit 1
    fi
fi

# Executa o restore
echo "💾 Restaurando banco de dados..."
docker exec -i -e PGPASSWORD="$POSTGRES_PASSWORD" "$CONTAINER_NAME" \
    psql -U "$POSTGRES_USER" -d postgres < "$BACKUP_FILE"

# Limpa arquivo temporário se foi criado
if [ -n "$TEMP_FILE" ] && [ -f "$TEMP_FILE" ]; then
    rm "$TEMP_FILE"
fi

echo "✨ Restore concluído com sucesso!"




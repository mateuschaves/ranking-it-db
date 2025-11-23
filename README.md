# Ranking IT - PostgreSQL Docker

Este projeto contém a configuração Docker para subir um serviço PostgreSQL.

## 📋 Pré-requisitos

- Docker instalado
- Docker Compose instalado

## 🚀 Como usar

### 1. Configurar variáveis de ambiente

Copie o arquivo de exemplo e configure suas variáveis:

```bash
cp .env.example .env
```

Edite o arquivo `.env` com suas configurações desejadas.

### 2. Subir o serviço

```bash
docker-compose up -d
```

### 3. Verificar se está rodando

```bash
docker-compose ps
```

### 4. Conectar ao banco de dados

Você pode conectar usando qualquer cliente PostgreSQL:

- **Host:** localhost
- **Porta:** 5432 (ou a porta configurada no `.env`)
- **Database:** ranking_db (ou o valor de `POSTGRES_DB` no `.env`)
- **User:** ranking_user (ou o valor de `POSTGRES_USER` no `.env`)
- **Password:** ranking_password (ou o valor de `POSTGRES_PASSWORD` no `.env`)

### 5. Executar comandos SQL

```bash
docker-compose exec postgres psql -U ranking_user -d ranking_db
```

## 📁 Scripts de inicialização

Coloque arquivos SQL no diretório `init-scripts/` para que sejam executados automaticamente na primeira inicialização do banco de dados.

Exemplo:
```bash
mkdir -p init-scripts
echo "CREATE TABLE IF NOT EXISTS users (id SERIAL PRIMARY KEY, name VARCHAR(100));" > init-scripts/01-init.sql
```

## 🛠️ Comandos úteis

### Parar o serviço
```bash
docker-compose down
```

### Parar e remover volumes (apaga os dados)
```bash
docker-compose down -v
```

### Ver logs
```bash
docker-compose logs -f postgres
```

### Rebuild da imagem
```bash
docker-compose build --no-cache
```

### Acessar o container
```bash
docker-compose exec postgres sh
```

## 💾 Backup e Restore

### Fazer backup

Execute o script de backup:

```bash
./backup.sh
```

Isso criará um arquivo de backup com timestamp no diretório `backups/`:
- `backups/backup_20240101_120000.sql.gz`

Você também pode especificar um nome personalizado:

```bash
./backup.sh meu_backup
```

### Restaurar backup

Para restaurar um backup:

```bash
./restore.sh backup_20240101_120000.sql.gz
```

Ou com o caminho completo:

```bash
./restore.sh backups/backup_20240101_120000.sql.gz
```

**⚠️ ATENÇÃO:** O restore irá sobrescrever o banco de dados atual. Certifique-se de fazer um backup antes de restaurar!

### Backup automático (cron)

Para configurar backups automáticos, adicione ao crontab:

```bash
# Backup diário às 2h da manhã
0 2 * * * cd /caminho/para/ranking-it-db && ./backup.sh >> logs/backup.log 2>&1

# Backup a cada 6 horas
0 */6 * * * cd /caminho/para/ranking-it-db && ./backup.sh >> logs/backup.log 2>&1
```

### Listar backups

```bash
ls -lh backups/
```

## 💿 Armazenamento de Dados

### Volume do Banco de Dados

As informações cruciais do banco de dados ficam armazenadas no **volume Docker nomeado `postgres_data`**.

- **Nome do volume:** `postgres_data`
- **Caminho no container:** `/var/lib/postgresql/data`
- **Localização física no sistema:**
  - **Linux:** `/var/lib/docker/volumes/ranking-it-db_postgres_data/_data`
  - **macOS/Windows:** Dentro da VM do Docker Desktop (acessível via Docker)

### Comandos úteis para gerenciar o volume

```bash
# Listar volumes
docker volume ls

# Inspecionar o volume (mostra localização física)
docker volume inspect ranking-it-db_postgres_data

# Ver o tamanho do volume
docker system df -v

# Fazer backup do volume diretamente (alternativa ao pg_dump)
docker run --rm -v ranking-it-db_postgres_data:/data -v $(pwd)/backups:/backup \
  alpine tar czf /backup/volume_backup_$(date +%Y%m%d_%H%M%S).tar.gz -C /data .

# Remover o volume (⚠️ APAGA TODOS OS DADOS!)
docker-compose down -v
```

### ⚠️ Importante

- O volume `postgres_data` persiste os dados mesmo quando o container é removido
- Para **apagar todos os dados**, use: `docker-compose down -v`
- Para **manter os dados**, use apenas: `docker-compose down`
- O volume é criado automaticamente na primeira execução de `docker-compose up`

## 📝 Notas

- Os dados são persistidos em um volume Docker chamado `postgres_data`
- O healthcheck verifica se o PostgreSQL está pronto para receber conexões
- Scripts SQL em `init-scripts/` são executados apenas na primeira inicialização
- Os backups são salvos no diretório `backups/` e são comprimidos automaticamente


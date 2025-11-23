FROM postgres:16-alpine

# Expõe a porta padrão do PostgreSQL
EXPOSE 5432

# As variáveis de ambiente serão passadas pelo docker-compose.yml
# O comando padrão do postgres já está configurado na imagem base
# Scripts SQL em init-scripts/ são montados como volume pelo docker-compose.yml
# e executados automaticamente em /docker-entrypoint-initdb.d/


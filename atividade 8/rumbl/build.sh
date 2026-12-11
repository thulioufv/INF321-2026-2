
#!/usr/bin/env bash

set -o errexit

# Instalação das dependências de produção
mix deps.get --only prod

# Compilação da aplicação
MIX_ENV=prod mix compile

# Compilação dos arquivos de frontend
MIX_ENV=prod mix assets.build 
MIX_ENV=prod mix assets.deploy

# Migrações do banco de dados
# MIX_ENV=prod mix ecto.migrate

# Geração e compilação da release Phoenix
MIX_ENV=prod mix phx.gen.release
MIX_ENV=prod mix release --overwrite

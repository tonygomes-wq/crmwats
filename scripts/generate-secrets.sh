#!/bin/bash

# =============================================================================
# Script para Gerar Secrets de Produção - EVO CRM Community
# =============================================================================
# Este script gera todos os secrets necessários para deploy em produção
# =============================================================================

set -e

echo "=========================================="
echo "  EVO CRM Community - Gerador de Secrets"
echo "=========================================="
echo ""

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Função para gerar secret
generate_secret() {
    local name=$1
    local command=$2
    local value=$(eval $command)
    echo -e "${GREEN}${name}:${NC}"
    echo "$value"
    echo ""
}

echo -e "${YELLOW}Gerando secrets... (guarde esses valores em local seguro!)${NC}"
echo ""

# Database
echo "# ============================================="
echo "# DATABASE"
echo "# ============================================="
generate_secret "POSTGRES_PASSWORD" "openssl rand -base64 32 | tr -d '\n'"

# Redis
echo "# ============================================="
echo "# REDIS"
echo "# ============================================="
generate_secret "REDIS_PASSWORD" "openssl rand -base64 32 | tr -d '\n'"

# JWT & Encryption
echo "# ============================================="
echo "# JWT & ENCRYPTION"
echo "# ============================================="
generate_secret "SECRET_KEY_BASE" "openssl rand -base64 64 | tr -d '\n'"
generate_secret "JWT_SECRET_KEY" "openssl rand -base64 64 | tr -d '\n'"
generate_secret "ENCRYPTION_KEY" "openssl rand -base64 32 | tr -d '\n'"

# API Tokens
echo "# ============================================="
echo "# API TOKENS"
echo "# ============================================="

# Verifica se uuidgen está disponível
if command -v uuidgen &> /dev/null; then
    generate_secret "EVOAI_CRM_API_TOKEN" "uuidgen | tr '[:upper:]' '[:lower:]'"
    generate_secret "BOT_RUNTIME_SECRET" "uuidgen | tr '[:upper:]' '[:lower:]'"
else
    # Fallback para sistemas sem uuidgen
    generate_secret "EVOAI_CRM_API_TOKEN" "cat /proc/sys/kernel/random/uuid 2>/dev/null || python3 -c 'import uuid; print(uuid.uuid4())'"
    generate_secret "BOT_RUNTIME_SECRET" "cat /proc/sys/kernel/random/uuid 2>/dev/null || python3 -c 'import uuid; print(uuid.uuid4())'"
fi

echo "=========================================="
echo -e "${GREEN}✓ Secrets gerados com sucesso!${NC}"
echo "=========================================="
echo ""
echo -e "${YELLOW}IMPORTANTE:${NC}"
echo "1. Copie esses valores para um gerenciador de senhas"
echo "2. Adicione-os ao arquivo .env ou nas variáveis de ambiente do Easypanel"
echo "3. NUNCA commite esses valores no Git"
echo "4. Mantenha um backup seguro desses secrets"
echo ""

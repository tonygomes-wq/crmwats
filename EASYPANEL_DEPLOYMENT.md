# Guia de Deploy no Easypanel - EVO CRM Community

Este guia detalha o processo completo de deploy da aplicação EVO CRM Community no Easypanel.

## 📋 Pré-requisitos

- Conta no Easypanel
- Domínio configurado (ex: `your-domain.com`)
- Acesso SMTP para envio de emails
- (Opcional) Bucket S3 para armazenamento de arquivos

## 🔐 Passo 1: Gerar Secrets de Produção

Execute os comandos abaixo para gerar secrets seguros:

```bash
# SECRET_KEY_BASE e JWT_SECRET_KEY (64 bytes)
openssl rand -base64 64 | tr -d '\n'

# ENCRYPTION_KEY (32 bytes)
openssl rand -base64 32 | tr -d '\n'

# EVOAI_CRM_API_TOKEN e BOT_RUNTIME_SECRET (UUID)
uuidgen

# POSTGRES_PASSWORD e REDIS_PASSWORD (senha forte)
openssl rand -base64 32 | tr -d '\n'
```

Guarde esses valores em um local seguro (ex: gerenciador de senhas).

## 🌐 Passo 2: Configurar DNS

Configure os seguintes registros DNS no seu provedor:

```
Tipo A:
your-domain.com          → IP do Easypanel
api.your-domain.com      → IP do Easypanel

Ou use CNAME se o Easypanel fornecer um domínio:
your-domain.com          → CNAME easypanel-provided-domain
api.your-domain.com      → CNAME easypanel-provided-domain
```

## 📝 Passo 3: Configurar Variáveis de Ambiente

1. Copie o arquivo `.env.production` e preencha com seus valores:

```bash
cp .env.production .env
```

2. Edite `.env` e substitua TODOS os valores `CHANGE_ME_*`:

### Valores Críticos (OBRIGATÓRIOS):

```env
# Database
POSTGRES_PASSWORD=<senha-gerada-passo-1>
POSTGRES_DATABASE=evo_community_prod

# Redis
REDIS_PASSWORD=<senha-gerada-passo-1>

# Secrets
SECRET_KEY_BASE=<secret-gerado-passo-1>
JWT_SECRET_KEY=<secret-gerado-passo-1>
ENCRYPTION_KEY=<encryption-key-gerado-passo-1>
EVOAI_CRM_API_TOKEN=<uuid-gerado-passo-1>
BOT_RUNTIME_SECRET=<uuid-gerado-passo-1>

# Domínios
DOMAIN=your-domain.com
FRONTEND_URL=https://your-domain.com
BACKEND_URL=https://api.your-domain.com
PROCESSOR_APP_URL=https://api.your-domain.com
CORS_ORIGINS=https://your-domain.com,https://api.your-domain.com

# Frontend URLs
VITE_API_URL=https://api.your-domain.com
VITE_AUTH_API_URL=https://api.your-domain.com
VITE_EVOAI_API_URL=https://api.your-domain.com
VITE_AGENT_PROCESSOR_URL=https://api.your-domain.com

# SMTP
MAILER_SENDER_EMAIL=noreply@your-domain.com
SMTP_ADDRESS=smtp.your-provider.com
SMTP_PORT=587
SMTP_USERNAME=your-smtp-username
SMTP_PASSWORD=your-smtp-password
```

## 🚀 Passo 4: Deploy no Easypanel

### Opção A: Deploy via Docker Compose (Recomendado)

1. No Easypanel, crie um novo projeto: **"EVO CRM Community"**

2. Adicione um novo serviço do tipo **"Docker Compose"**

3. Cole o conteúdo do arquivo `easypanel-compose.yml`

4. Configure as variáveis de ambiente:
   - Vá em **Settings → Environment Variables**
   - Adicione TODAS as variáveis do arquivo `.env`
   - ⚠️ **IMPORTANTE**: Marque as variáveis sensíveis como "Secret"

5. Configure os volumes persistentes:
   - `postgres_data` → `/var/lib/postgresql/data`
   - `redis_data` → `/data`
   - `processor_logs` → `/app/logs`

6. Configure os domínios:
   - **Frontend** (`evo-frontend`): `your-domain.com` → porta `80`
   - **API Gateway** (`evo-gateway`): `api.your-domain.com` → porta `3030`

7. Habilite SSL/TLS automático para ambos os domínios

8. Clique em **Deploy**

### Opção B: Deploy Manual (Serviços Individuais)

Se preferir criar cada serviço separadamente:

1. **PostgreSQL**:
   - Imagem: `pgvector/pgvector:pg16`
   - Volume: `/var/lib/postgresql/data`
   - Variáveis: `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`

2. **Redis**:
   - Imagem: `redis:alpine`
   - Volume: `/data`
   - Command: `redis-server --requirepass ${REDIS_PASSWORD} --appendonly yes`

3. **Auth Service**:
   - Imagem: `evoapicloud/evo-auth-service-community:latest`
   - Porta interna: `3001`
   - Adicionar todas as variáveis de ambiente

4. **CRM Service**:
   - Imagem: `evoapicloud/evo-ai-crm-community:latest`
   - Porta interna: `3000`

5. **Core Service**:
   - Imagem: `evoapicloud/evo-ai-core-service-community:latest`
   - Porta interna: `5555`

6. **Processor Service**:
   - Imagem: `evoapicloud/evo-ai-processor-community:latest`
   - Porta interna: `8000`
   - Volume: `/app/logs`

7. **Bot Runtime**:
   - Imagem: `evoapicloud/evo-bot-runtime:latest`
   - Porta interna: `8080`

8. **Nginx Gateway**:
   - Build do Dockerfile em `./nginx`
   - Porta: `3030`
   - Domínio: `api.your-domain.com`

9. **Frontend**:
   - Imagem: `evoapicloud/evo-ai-frontend-community:latest`
   - Porta: `80`
   - Domínio: `your-domain.com`

## 🔍 Passo 5: Verificar Deploy

Após o deploy, verifique se todos os serviços estão rodando:

1. **Healthchecks**:
   ```bash
   curl https://api.your-domain.com/health
   curl https://api.your-domain.com/api/v1/auth/health
   ```

2. **Logs**:
   - Verifique os logs de cada serviço no Easypanel
   - Procure por erros de conexão ou configuração

3. **Ordem de Inicialização**:
   - PostgreSQL e Redis devem iniciar primeiro
   - Auth Service deve iniciar e fazer seed
   - CRM Service deve iniciar depois do Auth
   - Demais serviços podem iniciar em paralelo

## 👤 Passo 6: Primeiro Acesso

1. Acesse: `https://your-domain.com`

2. Credenciais padrão (criadas pelo seed):
   ```
   Email: support@evo-auth-service-community.com
   Senha: Password@123
   ```

3. **⚠️ IMPORTANTE**: Altere a senha imediatamente após o primeiro login!

## 🔧 Passo 7: Configurações Pós-Deploy

### Alterar Senha do Admin

1. Faça login com as credenciais padrão
2. Vá em **Profile → Security**
3. Altere a senha para uma senha forte

### Configurar Storage (Opcional)

Se quiser usar S3 para uploads:

1. Adicione as variáveis no Easypanel:
   ```env
   ACTIVE_STORAGE_SERVICE=amazon
   STORAGE_BUCKET_NAME=your-bucket
   STORAGE_ACCESS_KEY_ID=your-key
   STORAGE_SECRET_ACCESS_KEY=your-secret
   STORAGE_REGION=us-east-1
   ```

2. Reinicie os serviços `evo-auth` e `evo-crm`

### Configurar Backup do PostgreSQL

1. No Easypanel, configure backup automático do volume `postgres_data`
2. Recomendado: backup diário com retenção de 7 dias

## 🐛 Troubleshooting

### Erro: "Database connection failed"

- Verifique se o PostgreSQL está rodando
- Confirme as credenciais em `POSTGRES_*`
- Verifique os logs do PostgreSQL

### Erro: "Redis connection refused"

- Verifique se o Redis está rodando
- Confirme a senha em `REDIS_PASSWORD`
- Verifique a URL de conexão

### Erro: "CORS policy blocked"

- Verifique se `CORS_ORIGINS` inclui seu domínio frontend
- Formato correto: `https://domain.com,https://api.domain.com` (sem espaços)

### Frontend não carrega

- Verifique se as variáveis `VITE_*` estão corretas
- Rebuild o frontend se mudou as variáveis
- Verifique se o SSL está configurado

### Emails não são enviados

- Verifique as configurações SMTP
- Teste a conexão SMTP manualmente
- Verifique os logs do Sidekiq

### Serviços não se comunicam

- Verifique se todos estão na mesma rede Docker
- Confirme que os nomes dos serviços estão corretos
- Verifique os healthchecks

## 📊 Monitoramento

### Logs Importantes

```bash
# Ver logs de todos os serviços
docker compose -f easypanel-compose.yml logs -f

# Ver logs de um serviço específico
docker compose -f easypanel-compose.yml logs -f evo-crm

# Ver logs do Sidekiq (jobs assíncronos)
docker compose -f easypanel-compose.yml logs -f evo-crm-sidekiq
```

### Métricas a Monitorar

- **CPU/RAM**: Cada serviço
- **Disco**: Volumes do PostgreSQL e Redis
- **Healthchecks**: Todos os endpoints `/health`
- **Response Time**: API Gateway
- **Sidekiq Queue**: Tamanho da fila de jobs

## 🔄 Atualizações

Para atualizar a aplicação:

```bash
# Pull das novas imagens
docker compose -f easypanel-compose.yml pull

# Restart dos serviços
docker compose -f easypanel-compose.yml up -d
```

No Easypanel, você pode configurar auto-deploy quando novas imagens são publicadas.

## 🔒 Segurança

### Checklist de Segurança

- [ ] Todos os secrets foram alterados dos valores padrão
- [ ] SSL/TLS está habilitado em todos os domínios
- [ ] Senha do admin foi alterada
- [ ] Firewall configurado (apenas portas 80/443 expostas)
- [ ] Backup do PostgreSQL configurado
- [ ] Variáveis sensíveis marcadas como "Secret" no Easypanel
- [ ] CORS configurado corretamente
- [ ] Rate limiting habilitado no Nginx

### Recomendações Adicionais

1. **Habilite 2FA** para o usuário admin
2. **Configure alertas** para falhas de serviço
3. **Monitore logs** regularmente
4. **Mantenha backups** em local separado
5. **Teste o restore** dos backups periodicamente

## 📞 Suporte

- **Documentação**: https://docs.evolutionfoundation.com.br
- **Community**: https://evolutionfoundation.com.br/community
- **Issues**: GitHub repositories dos submodules

## 📝 Notas Finais

- **Tempo estimado de deploy**: 15-30 minutos
- **Recursos mínimos recomendados**: 4 CPU, 8GB RAM, 50GB disco
- **Custo estimado**: Varia conforme o plano do Easypanel

Boa sorte com seu deploy! 🚀

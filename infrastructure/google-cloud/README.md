# Google Cloud (Cloud Run + Artifact Registry)

Configuração única para o GitHub Actions publicar a API sem chave JSON, usando Workload
Identity Federation. Rode com o `gcloud` autenticado na sua conta. Crie também um alerta de
orçamento (Billing → Budgets) com valor baixo para não ter surpresas.

```bash
PROJECT_ID=spendly-xxxxxx          # seu projeto
REGION=southamerica-east1
REPO=gildo-cordeiro/spendly
PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format='value(projectNumber)')

gcloud config set project "$PROJECT_ID"
gcloud services enable run.googleapis.com artifactregistry.googleapis.com \
  iamcredentials.googleapis.com sts.googleapis.com

# Repositório de imagens
gcloud artifacts repositories create spendly --repository-format=docker --location="$REGION"

# Mantém só as 3 imagens mais recentes (dentro do armazenamento gratuito)
cat > /tmp/cleanup.json <<'JSON'
[{"name":"keep-recent","action":{"type":"Keep"},"mostRecentVersions":{"keepCount":3}},
 {"name":"delete-old","action":{"type":"Delete"},"condition":{"olderThan":"1d"}}]
JSON
gcloud artifacts repositories set-cleanup-policies spendly --location="$REGION" \
  --policy=/tmp/cleanup.json --no-dry-run

# Service account de deploy
gcloud iam service-accounts create deployer --display-name="GitHub Actions deploy"
SA="deployer@$PROJECT_ID.iam.gserviceaccount.com"

# A service account leva alguns segundos para ficar visível ao IAM
until gcloud iam service-accounts describe "$SA" >/dev/null 2>&1; do sleep 5; done

for role in roles/run.admin roles/artifactregistry.writer roles/iam.serviceAccountUser; do
  until gcloud projects add-iam-policy-binding "$PROJECT_ID" --member="serviceAccount:$SA" \
    --role="$role" --condition=None >/dev/null; do
    echo "Aguardando propagação da service account..."; sleep 10
  done
done

# Workload Identity Federation restrito a este repositório
gcloud iam workload-identity-pools create github --location=global
gcloud iam workload-identity-pools providers create-oidc github --location=global \
  --workload-identity-pool=github --issuer-uri="https://token.actions.githubusercontent.com" \
  --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository" \
  --attribute-condition="assertion.repository=='$REPO'"
gcloud iam service-accounts add-iam-policy-binding "$SA" \
  --role=roles/iam.workloadIdentityUser --condition=None \
  --member="principalSet://iam.googleapis.com/projects/$PROJECT_NUMBER/locations/global/workloadIdentityPools/github/attribute.repository/$REPO"

echo "GCP_WORKLOAD_IDENTITY_PROVIDER=projects/$PROJECT_NUMBER/locations/global/workloadIdentityPools/github/providers/github"
echo "GCP_SERVICE_ACCOUNT=$SA"
```

Cadastre os valores impressos como GitHub Secrets, e `GCP_PROJECT_ID` / `GCP_REGION`
como GitHub Variables (ver [docs/deploy.md](../../docs/deploy.md)).

O serviço do Cloud Run (`spendly-api`) é criado no primeiro deploy, com
`min-instances=0` e `max-instances=2` para ficar no plano gratuito. Os bindings são
idempotentes: se o script parar no meio, rode de novo só os comandos que faltaram.

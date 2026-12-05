# lucas-clc16-network-iac

Infraestrutura de rede na AWS provisionada com **Terraform** — entrega da disciplina **Cloud Automation (CLC16)**.

**Aluno:** Lucas Marigliani Sylvestre

## Arquitetura

VPC `172.16.0.0/16` em `us-east-1`, distribuída em duas zonas de disponibilidade para alta disponibilidade:

| Zona | Subnet pública | Subnet privada | Saída das privadas |
|---|---|---|---|
| us-east-1a | 172.16.1.0/24 | 172.16.10.0/24 | NAT Gateway 1a |
| us-east-1c | 172.16.2.0/24 | 172.16.20.0/24 | NAT Gateway 1c |

- **Internet Gateway** + **route table pública** (`0.0.0.0/0 → IGW`) compartilhada pelas duas subnets públicas.
- **Um NAT Gateway por zona** (cada um com seu Elastic IP), cada um com sua **route table privada** (`0.0.0.0/0 → NAT`). Assim, a falha de uma zona não derruba a saída para a internet da outra.
- **VPC Flow Logs** enviados ao S3 e **security group default sem regras**, para atender ao Checkov (CKV2_AWS_11 e CKV2_AWS_12).
- **State remoto no S3** (`backend.tf`), criptografado.
- Tags padrão em todos os recursos via `default_tags` no provider.

## Estrutura

```
├── backend.tf      # state remoto no S3
├── providers.tf    # provider AWS + default_tags
├── variables.tf    # nomes, ambiente, CIDR
├── main.tf         # VPC, subnets, IGW, NAT, route tables, flow logs
├── outputs.tf      # IDs dos recursos criados
└── .github/workflows
    ├── checkov.yaml  # análise de segurança em Pull Requests
    └── apply.yaml    # terraform apply no push para a main
```

## Como executar

1. Crie um bucket S3 em `us-east-1` para o state (aqui: `terraform-state-lucas-clc16-637423570572-us-east-1`) e use o nome dele em `backend.tf` e em `variables.tf` (`logs_bucket_name`).
2. Configure as credenciais da AWS (`aws configure` ou variáveis de ambiente).
3. Rode:

```bash
terraform init
terraform plan
terraform apply
```

Para remover tudo: `terraform destroy`.

### Via GitHub Actions

Cadastre em *Settings → Secrets and variables → Actions* os secrets `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` e `AWS_SESSION_TOKEN`, e crie o environment `production`. Todo push para a `main` executa o `terraform apply`. Pull Requests passam pelo Checkov.

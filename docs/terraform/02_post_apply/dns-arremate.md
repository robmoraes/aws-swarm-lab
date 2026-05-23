# Arremate de DNS pos-apply

Este arquivo e um modelo. Preencha os valores localmente a partir dos outputs
do Terraform e nao versione identificadores obtidos de uma conta AWS real.

## Dados atuais

- Conta AWS: `<aws-account-id>`
- Regiao: `us-east-1`
- Dominio: `example.com`
- ALB: `<alb-name>`
- ALB status: `active`
- ALB DNS name: `<alb-dns-name>`
- ALB hosted zone ID: `<alb-zone-id>`
- Certificado ACM usado pelo ALB: `<acm-certificate-arn>`

## Registros DNS desejados

Apontar o dominio principal e o wildcard para o ALB.

```text
example.com      -> <alb-dns-name>
*.example.com    -> <alb-dns-name>
```

## Se o DNS for configurado no Route 53

Criar registros do tipo `A` com `Alias` para o ALB:

```text
Name: example.com
Type: A
Alias: Yes
Alias target: <alb-dns-name>
Hosted zone ID do ALB: <alb-zone-id>
Evaluate target health: opcional
```

```text
Name: *.example.com
Type: A
Alias: Yes
Alias target: <alb-dns-name>
Hosted zone ID do ALB: <alb-zone-id>
Evaluate target health: opcional
```

Na tela do Route 53, ao escolher:

```text
Route traffic to: Application and Classic Load Balancer
Region: US East (N. Virginia)
```

o terceiro campo pode mostrar o destino com prefixo `dualstack`:

```text
dualstack.<alb-dns-name>
```

Isso esta correto para alias de Application Load Balancer. Use essa opcao.

## Se o DNS for configurado fora do Route 53

Para o wildcard, normalmente usar `CNAME`:

```text
Name: *
Type: CNAME
Value: <alb-dns-name>
```

Para o dominio principal, alguns provedores nao permitem `CNAME` no apex/root. Nesse caso procurar por uma opcao equivalente:

- `ALIAS`
- `ANAME`
- `CNAME flattening`

Nao apontar o dominio principal diretamente para os IPs publicos do ALB.

## O que nao usar

- Nao usar os IPs publicos/EIPs exibidos para o ALB.
- Nao apontar DNS para IP publico de manager ou worker.
- Nao criar registro direto para `manager-1`, `manager-2`, `manager-3` como entrada publica de workloads.

O destino publico dos workloads deve ser sempre o ALB.

## Como validar

Validar resolucao DNS:

```bash
dig example.com
dig app.example.com
dig +short example.com
dig +short app.example.com
```

Validar HTTP/HTTPS depois que Traefik e workloads estiverem publicados:

```bash
curl -I https://example.com
curl -I https://app.example.com
```

Antes de Traefik/workloads estarem prontos, e normal o DNS resolver mas o ALB responder erro, timeout ou health check sem targets saudaveis.

## Como recuperar os dados pelo Terraform

```bash
cd infrastructure/terraform
terraform output alb_dns_name
terraform output alb_zone_id
terraform output certificate_arn
```

## Observacao sobre destroy/recreate

Se o Terraform destruir e recriar o ALB, o DNS name do ALB pode mudar.

Nesse caso:

- O registro DNS manual continuara existindo.
- O registro passara a apontar para um ALB antigo/inexistente.
- Sera necessario atualizar manualmente os registros para o novo `alb_dns_name`.

## Chave SSH dedicada

A execucao deve usar uma chave SSH dedicada ao cluster, configurada fora do Git:

```text
Chave privada local: ~/.ssh/swarm-lab
Chave publica local: ~/.ssh/swarm-lab.pub
Key pair criada pelo Terraform na AWS: swarm-lab-admin
```

Nao reutilize uma chave destinada a outro ambiente.

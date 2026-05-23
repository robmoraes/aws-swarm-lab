# Requisitos

## Tags obrigatórias para recursos AWS

| Tag           | Exemplo                        | Objetivo            | Default Value                |
| ------------- | ------------------------------ | ------------------- | ---------------------------- |
| `Project`     | `portfolio` / `dslab`          | projeto lógico      |                              |
| `Environment` | `prod` / `lab` / `dev`         | ambiente            |                              |
| `Owner`       | `example-owner`                | ownership           | example-owner                |
| `ManagedBy`   | `manual` / `terraform`         | governança          |                              |
| `Purpose`     | `portfolio-site`               | função              |                              |
| `Domain`      | `example.com`                  | dominio relacionado | example.com                  |

## 1. Route 53: Hosting Zone

- Criar zona hospedada pública no `Amazon Route 53`
- Configurar o dominio escolhido, por exemplo `example.com`, no registrador
  utilizando os servidores DNS fornecidos pela AWS (`NS records`)
- Validar propagação e autoridade DNS utilizando ferramentas como:
  - `dig NS example.com`
  - `whois`
- Manter o domínio principal reservado para futura entrada do cluster
  (`Load Balancer` / `Traefik`)
- Utilizar inicialmente apenas subdomínios auxiliares para testes e
  serviços isolados

STATUS: a executar no ambiente local

## 2. ACM: Certificados TLS

- Criar certificado público no `AWS Certificate Manager (ACM)`
- Emitir certificado para:
  - `example.com`
  - `*.example.com`
- Utilizar validação via DNS (`DNS Validation`)
- Criar automaticamente os registros `CNAME` de validação no `Route 53`
- Aguardar emissão do certificado pelo ACM
- Utilizar a região `us-east-1`
- Deixar o certificado previamente preparado para uso futuro com:
  - `Application Load Balancer`
  - `CloudFront`
  - `Traefik`
  - serviços HTTPS do cluster

STATUS: a executar no ambiente local

## 3. AWS Client local

Uso do CLI da aws para execução de comandos necessários para auxiliar
na fabricação do terraform

```bash
aws --profile my-aws-profile commands
```

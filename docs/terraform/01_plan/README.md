# Plano de Execucao

Leia os arquivos na ordem numerica.

## Ordem dos passos

1. [00 - Visao Geral](00-visao-geral.md)
2. [01 - Pre-requisitos](01-prerequisitos.md)
3. [02 - Decisoes de Arquitetura](02-decisoes-de-arquitetura.md)
4. [03 - Bootstrap do Terraform State](03-bootstrap-terraform-state.md)
5. [04 - Rede, Acesso e Seguranca](04-rede-acesso-e-seguranca.md)
6. [05 - Provisionamento da Infraestrutura com Terraform](05-provisionamento-infra-terraform.md)
7. [06 - Configuracao do Docker com Ansible](06-configuracao-docker-ansible.md)
8. [07 - Inicializacao do Docker Swarm](07-inicializacao-docker-swarm.md)
9. [08 - DNS, Publicacao e Workloads](08-dns-publicacao-e-workloads.md)
10. [09 - Operacao, Custos e Destruicao](09-operacao-custos-destruicao.md)

## Resumo

O plano assume que a criacao da infraestrutura sera feita com Terraform e a configuracao dos hosts sera feita com Ansible.

Os pre-requisitos externos sao minimos:

- Conta AWS ativa
- Credenciais AWS configuradas
- Ferramentas locais instaladas
- Dominio registrado, caso DNS publico seja usado
- State local do Terraform no inicio do projeto

VPN e Elastic IP nao sao obrigatorios para o primeiro provisionamento.

DNS, ACM e ALB fazem parte da decisao de publicacao HA:

- ACM gerencia o certificado wildcard.
- ALB e o ponto de entrada publico com HTTPS.
- Traefik roda nos 3 managers e faz apenas roteamento interno.
- EIP nao sera usado nos managers como ponto de entrada publico.

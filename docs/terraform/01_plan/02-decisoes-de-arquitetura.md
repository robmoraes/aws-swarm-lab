# 02 - Decisoes de Arquitetura

Este passo registra decisoes que devem ser tomadas antes da implementacao.

## Regiao AWS

Decisao definida:

- Usar `us-east-1` Norte da Virginia como regiao padrao do projeto.

O desenho desejado usa 4 zonas de disponibilidade:

- `us-east-1a`: `manager-1`
- `us-east-1b`: `manager-2`
- `us-east-1c`: `manager-3`
- `us-east-1d`: `worker-1` e `worker-2`

Observacoes:

- Manter cada manager em uma zona diferente.
- Colocar os dois workers juntos na quarta zona.
- Validar as zonas disponiveis na conta, pois nomes como `us-east-1a` podem mapear para zonas fisicas diferentes entre contas AWS.
- Se alguma dessas zonas nao estiver disponivel, usar as 4 primeiras zonas disponiveis em `us-east-1` mantendo a mesma distribuicao logica.

## Tipo de instancia

Como o objetivo e workload leve, baixo custo e maior compatibilidade com imagens Docker, usar instancias AMD64/x86_64.

Opcoes iniciais recomendadas:

- `t3.micro`
- `t3.small`

Decisao definida:

- Usar arquitetura AMD64/x86_64.
- Nao usar instancias ARM/Graviton no desenho inicial.
- Comecar com `t3.micro` ou `t3.small`, conforme necessidade minima de memoria.

Motivo:

- AMD64/x86_64 tende a ser mais compativel com imagens Docker existentes.
- Evita bloqueios com imagens que nao tenham suporte multi-arch.
- Reduz variaveis durante a fase inicial do portfolio.

## Sistema operacional

Decisao definida:

- Usar Ubuntu Server como sistema operacional padrao do cluster.
- Usar AMI Ubuntu Server AMD64/x86_64.
- Preferir uma versao LTS suportada.
- Fixar explicitamente o ID da AMI usada pelas instancias depois do primeiro `plan` validado.

Motivo:

- Boa compatibilidade com Docker Engine.
- Documentacao ampla.
- Facil integracao com Ansible.
- Base comum para exemplos de portfolio e laboratorio.

## Controle de AMI e substituicao de instancias

Decisao definida:

- O Terraform pode buscar dinamicamente a AMI Ubuntu LTS mais recente apenas para descobrir uma imagem inicial adequada.
- Apos escolher a AMI inicial, o ID deve ser informado explicitamente em `ubuntu_ami_id`.
- Nao deixar `most_recent = true` controlando continuamente as instancias ja criadas do cluster.
- Atualizacoes de AMI devem ser tratadas como operacao planejada de substituicao de nodes.

Motivo:

- Mudanca no campo `ami` de uma `aws_instance` normalmente exige substituicao da instancia.
- Se uma AMI nova for publicada e o Terraform passar a seleciona-la automaticamente, um `plan` futuro pode propor recriar managers e workers.
- Recriar managers sem controle pode afetar o quorum do Docker Swarm.
- Recriar varios nodes de uma vez pode indisponibilizar workloads e armazenamento temporario local.

Procedimento recomendado para atualizacao futura:

- Revisar a nova AMI fora do fluxo normal de manutencao.
- Atualizar `ubuntu_ami_id` de forma explicita.
- Substituir nodes de maneira controlada, preferencialmente um por vez.
- Comecar por workers quando possivel.
- Para managers, garantir quorum antes, durante e depois da substituicao.
- Evitar aplicar mudancas de AMI junto com outras alteracoes grandes de infraestrutura.

## EC2, VPS e VPC

Na AWS, o equivalente pratico de uma VPS sera uma instancia EC2.

A VPC nao e a maquina virtual. Ela e a rede privada onde as instancias EC2 serao criadas.

Neste projeto:

- EC2 representa os servidores do cluster.
- VPC representa a rede isolada do laboratorio.
- ALB representa o ponto de entrada publico e altamente disponivel.
- EIP representa um IP publico fixo opcional, mas nao sera usado para os managers no desenho com ALB.

## Subnets publicas ou privadas

Para reduzir custo, o plano inicial pode usar subnets publicas com Security Groups restritos.

Alternativas:

- Subnets publicas: menor custo, mais simples, sem NAT Gateway.
- Subnets privadas com NAT Gateway: mais proximo de producao, mas mais caro.
- Subnets privadas sem NAT Gateway: barato, mas exige VPC endpoints ou outra estrategia para atualizacoes e downloads.

Decisao recomendada:

- Usar subnets publicas no laboratorio.
- Restringir SSH ao IP fixo do operador.
- Permitir portas internas do Swarm apenas entre os nos do cluster.

## VPN

VPN nao e obrigatoria para criar o cluster.

Opcoes:

- Sem VPN: mais simples e barato.
- WireGuard em uma EC2 pequena: aumenta seguranca de acesso administrativo.
- AWS Client VPN: gerenciado, mas adiciona custo.

Decisao recomendada:

- Nao usar VPN no primeiro provisionamento.
- Documentar uma evolucao futura com WireGuard ou SSM.

## Elastic IP

Elastic IP nao sera usado nos managers para entrada publica.

Decisao definida:

- Nao associar EIP aos managers para DNS publico do cluster.
- O DNS publico deve apontar para o ALB.
- Os nodes podem ter IP publico dinamico para acesso administrativo inicial via SSH.
- A porta `22/tcp` deve ficar liberada apenas para o IP fixo do operador.
- Se o acesso administrativo migrar para SSM ou VPN, os managers podem deixar de precisar de IP publico.

Motivo:

- O ALB ja fornece o endpoint publico estavel para workloads.
- EIP em managers criaria dependencia direta de hosts especificos.
- Evitar EIP reduz custo e superficie operacional.

## Load Balancer

Decisao definida:

- Usar um Application Load Balancer publico na frente do cluster.
- O ALB sera o ponto de entrada HTTP/HTTPS.
- O ALB sera associado ao certificado wildcard do ACM.
- O ALB encaminhara trafego para o Traefik rodando no Swarm.

Motivo:

- Permite praticar alta disponibilidade real na entrada publica.
- Remove dependencia de um unico manager como ponto de entrada.
- Centraliza TLS em um servico gerenciado.
- Mantem o Traefik focado em roteamento dinamico de aplicacoes.

## Certificados e TLS

Decisao definida:

- Usar AWS Certificate Manager para o certificado publico wildcard.
- O certificado deve cobrir `*.example.com`, substituido pelo dominio local na execucao.
- Se o dominio raiz tambem for usado, incluir `example.com` no mesmo certificado.
- O ALB termina HTTPS na porta `443`.
- O Traefik nao deve usar Let's Encrypt nem gerenciar `acme.json`.

Responsabilidades:

- ACM: emissao e renovacao do certificado.
- ALB: terminacao TLS e balanceamento publico.
- Traefik: roteamento interno por `Host` para os servicos do Swarm.

## Traefik

Decisao definida:

- Rodar Traefik nos 3 managers.
- Usar constraints do Swarm para limitar o Traefik aos nos managers.
- Publicar a porta interna usada pelo ALB nos managers.
- Nao atribuir ao Traefik responsabilidade por certificados publicos.

Motivo:

- Mantem o ponto de entrada do cluster tolerante a falha de um manager.
- Permite que o ALB envie trafego para managers saudaveis.
- Preserva roteamento dinamico por labels Docker sem acoplar TLS ao Swarm.

## Armazenamento compartilhado

Decisao definida:

- Usar Amazon EFS para armazenamento compartilhado de arquivos dos workloads.
- Criar o EFS via Terraform.
- Criar mount targets do EFS nas mesmas 4 zonas/subnets usadas pelo cluster.
- Permitir NFS `2049/tcp` apenas a partir dos Security Groups dos nodes que precisarem acessar o EFS.

Responsabilidades:

- Terraform cria o EFS, mount targets e regras de rede.
- Ansible instala clientes como `nfs-common` ou `amazon-efs-utils`, se o mount for feito no host.
- Stacks do Swarm definem quando e como os workloads usam volumes baseados no EFS.

Observacao:

- EFS deve ser usado para arquivos compartilhados, uploads, anexos e dados de aplicacao que tolerem NFS.
- EFS nao deve ser usado como armazenamento principal de banco de dados.

## Bancos de dados

Decisao definida:

- Usar Amazon RDS para bancos de dados dos workloads.
- O RDS sera criado e gerenciado manualmente, fora do Terraform deste cluster.
- Terraform nao deve criar, alterar ou destruir instancias RDS.
- Ansible nao deve instalar nem gerenciar bancos de dados.
- Nao rodar bancos de dados persistentes diretamente no Swarm como padrao do projeto.
- Nao armazenar dados de banco em EFS.

Motivo:

- RDS reduz o risco operacional de bancos dentro do cluster.
- Evita problemas de consistencia e performance com banco sobre NFS/EFS.
- Mantem o Swarm focado em aplicacoes e servicos stateless ou com storage de arquivos bem definido.

## Acesso ao RDS

Decisao definida:

- O Terraform sera dono dos Security Groups do cluster.
- O RDS e o Security Group do RDS continuam manuais/externos.
- Quando existir RDS, o Terraform recebera o ID do Security Group do RDS por variavel.
- O Terraform criara uma regra de ingress no Security Group do RDS permitindo acesso a partir do Security Group dos nodes do cluster.
- No `terraform destroy`, o Terraform removera apenas essa regra de ingress criada por ele.

Com esse desenho, ao destruir e reconstruir o cluster:

- O RDS permanece intacto.
- O Security Group do RDS permanece intacto.
- A regra temporaria criada pelo Terraform para o cluster antigo e removida.
- O novo cluster cria um novo Security Group de nodes.
- O Terraform cria novamente a regra no Security Group do RDS apontando para o novo Security Group dos nodes.

Evitar:

- Terraform gerenciar o Security Group inteiro do RDS.
- Terraform criar, alterar ou destruir o RDS.
- Gerenciar manualmente regras apontando para IPs publicos dos nodes.
- Usar CIDR amplo da VPC se for possivel usar referencia por Security Group.

Observacao importante:

- O RDS, o Security Group do RDS e os nodes do cluster precisam estar em uma topologia de rede compativel.
- O desenho mais simples e todos estarem na mesma VPC persistente.
- Se a VPC do cluster for destruida, o RDS manual nao deve depender dela. Caso contrario, o destroy pode falhar ou quebrar conectividade.

## DNS

DNS nao bloqueia a criacao do cluster, mas e parte da publicacao de workloads.

Decisao definida:

- Usar wildcard DNS para apontar `*.example.com` para o ALB.
- Se o DNS for gerenciado no Route 53, criar o registro via Terraform.
- Se o DNS permanecer fora da AWS, criar ou delegar o wildcard no provedor atual.

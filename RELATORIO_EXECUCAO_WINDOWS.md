**# Relatório de Execução e Validação — Plataforma ENADE**



**## 1. Objetivo**



**Documentar a configuração, execução e validação local da plataforma ENADE em ambiente Windows, registrando os procedimentos realizados e os testes funcionais executados.**



**## 2. Configuração do ambiente**



**- Clonagem e preparação do repositório.**

**- Configuração das variáveis de ambiente a partir do `.env.example`.**

**- Inicialização dos serviços com Docker Compose.**

**- Verificação dos serviços de API, frontend, Kafka, Elasticsearch, Redis, OpenLDAP, Kerberos e Worker.**



**## 3. Ajustes realizados para execução**



**Durante a inicialização, foram identificados problemas relacionados às quebras de linha dos scripts Shell utilizados nos containers Linux.**



**Foram ajustados localmente os seguintes arquivos:**



**- `infra/kerberos/init-kdc.sh`**

**- `infra/kerberos/es-role-mappings.sh`**

**- `scripts/with\_kerberos.sh`**



**Os arquivos foram convertidos para o padrão LF, permitindo sua execução correta no ambiente Docker.**



**Também foi realizada a reconstrução dos serviços API e Worker.**



**## 4. Testes funcionais**



**### 4.1. Busca de questões**



**Foi realizada uma pesquisa pelo termo "tecnologia", com retorno de questões, destaques dos termos encontrados e referências aos documentos PDF e respectivas páginas.**



**### 4.2. Cache Redis**



**Foi verificada a implementação do cache na API, incluindo geração de chaves, consulta ao Redis e armazenamento temporário dos resultados com expiração de 60 segundos.**



**### 4.3. Autenticação LDAP e perfis**



**Foram testados os perfis de estudante e professor.**



**Foi confirmada a diferenciação de permissões, com acesso aos indicadores por curso disponível exclusivamente para o perfil de professor.**



**### 4.4. Indicadores por curso**



**A funcionalidade foi executada e retornou 52 questões classificadas como "Não identificado", indicando a necessidade de aprimoramento dos metadados de curso.**



**## 5. Demonstração em vídeo**



**Foi realizada uma gravação de tela apresentando:**



**- Introdução ao projeto.**

**- Busca de questões.**

**- Demonstração do cache.**

**- Autenticação e diferenciação de perfis.**

**- Indicadores por curso.**



**## 6. Situação das alterações no Git**



**Durante a execução, foram identificados arquivos marcados como modificados pelo Git.**



**Após a análise por comparação de hashes com a versão original, foi confirmado que os conteúdos dos arquivos eram idênticos aos registrados no repositório.**



**As alterações locais de formatação foram restauradas, e a branch ficou sem diferenças em relação à versão original.**



**## 7. Conclusão**



**A plataforma foi executada e suas principais funcionalidades foram demonstradas em ambiente local.**



**Este documento registra os procedimentos realizados, os testes executados e as observações identificadas durante a validação.**



**Não foram identificadas alterações permanentes de código a serem incorporadas à branch principal. O objetivo deste registro é documentar o trabalho realizado e facilitar sua revisão pela equipe.**


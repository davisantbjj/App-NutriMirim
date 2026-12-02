# Projeto NutriMirim

## Integrantes

- Alexandre Afonso Silva Virgens
- Davi Santana Lóz
- Larissa Barbosa dos Santos
- Lorena Reis Santos
- Talita Santos das Virgens

## Turma

**Programação para Dispositivos Móveis - GP0015NOT07A**

## Breve descrição do projeto

O NutriMirim é um projeto voltado para a vigilância nutricional infantil, desenvolvido para apoiar Agentes Comunitários de Saúde (ACS), pediatras, médicos especialistas e nutricionistas no combate à desnutrição e ao nanismo em comunidades carentes e Unidades Básicas de Saúde (UBS).

## ATIVIDADE 01 — ANÁLISE DO ESTUDO DE CASO 02/02/2026

| Integrante | Responsabilidade |
| --- | --- |
| Davi Santana Lóz | Problema; públicos e usuários |
| Larissa Barbosa dos Santos | Personalidade, identidade e experiência; funcionalidades e características já definidas |
| Lorena Reis Santos | Contexto de uso; objetivo e proposta de valor |
| Talita Santos das Virgens | Restrições e condições; pontos de atenção |

## ATIVIDADE 02 — PESQUISA, BENCHMARK E PERSONAS - 09/09/2026

| Integrante | Responsabilidade |
| --- | --- |
| Alexandre Afonso Silva Virgens | Pesquisa |
| Davi Santana Lóz | Pesquisa e atualizar o CHANGELOG.md |
| Larissa Barbosa dos Santos | Benchmark e Apresentação |
| Lorena Reis Santos | Benchmark |
| Talita Santos das Virgens | Personas e atualizar o README.md |

## ATIVIDADE 03 — FUNCIONALIDADES E REQUISITOS - 16/09/2026 

| Integrante | Responsabilidade | 
| --- | --- | 
| Alexandre Afonso Silva Virgens | Requisitos não funcionais | 
| Davi Santana Lóz | CRUD e atualizar o CHANGELOG.md | 
| Larissa Barbosa dos Santos | Funcionalidades | 
| Lorena Reis Santos | Requisitos funcionais e apresentação | 
| Talita Santos das Virgens | Priorização e atualizar o README.md | 

## ATIVIDADE 04 e 05 — PROTOTIPAÇÃO, APRESENTAÇÃO E ENTREGA FINAL - 29/09/2026 

| Integrante | Responsabilidade | 
| --- | --- | 
| Alexandre Afonso Silva Virgens | Telas: Recuperação de senha 02A-02C | 
| Davi Santana Lóz | Telas: Abertura 01 - Login 02 - inicio 03 | 
| Larissa Barbosa dos Santos | Telas: Nova avaliação 04 - Cadastro da criança 05 - Registro de Medidas 06; Baixa fidelidade e justificativas.md | 
| Lorena Reis Santos | Telas: Dados da criança 10 - Perfil Profissional 11 - Cadastro de Crianças 12; Apresentação | 
| Talita Santos das Virgens |Telas: Resultado 07 - Curva de Crescimento 08 - Histórico 09; Atualizar o README.md e o CHANGELOG.md| 

## DESENVOLVIMENTO DO APLICATIVO EM FLUTTER - 04/11/2026

| Integrante | Responsabilidade |
| --- | --- |
| Davi Santana Lóz | Criação do projeto Flutter (`appnutrimirim/`) e importação do protótipo do Figma para o código |

## PLANEJAMENTO DO DESENVOLVIMENTO - 11/11/2026

| Integrante | Responsabilidade |
| --- | --- |
| Alexandre Afonso Silva Virgens |Desenvolvimento das telas de recuperação de senha, configuração da localização em português e implementação de testes de validação. | 
| Davi Santana Lóz | Revisão geral do código; criação do `CONTEXTO_IA.md` (contexto compartilhado para IAs, registro de prompts, padrão de commits e fluxo de branches); divisão das tasks de front-end e back-end; cronograma de entregas; Desenvolvimento das telas de Abertura, Login e Início. Correção da navegação, refatoração dos modelos de dados, padronização de datas e implementação de testes. | 
| Larissa Barbosa dos Santos | Desenvolvimento das telas de Nova Avaliação, Cadastro e Registro de Medidas. Melhorias de acessibilidade, seleção de datas e validação de CPF. | 
| Lorena Reis Santos | Desenvolvimento das telas de Dados da Criança, Perfil e Lista de Crianças. Melhorias na busca, ajustes de interface e implementação de testes. | 
| Talita Santos das Virgens | Desenvolvimento das telas de Resultado, Curva de Crescimento e Histórico. Correção da navegação, ordenação das avaliações e implementação de testes; Atualizar o README.md e o CHANGELOG.md|

## SEMANA 1 — BASE DE DADOS E TASKS FÁCEIS DO BACK-END - 18/11/2026

| Integrante | Responsabilidade |
| --- | --- |
| Alexandre Afonso Silva Virgens | Configuração do Firebase no projeto `app-nutrimirim` (Android, iOS e Web). Alto contraste com `ThemeExtension` (`lib/theme/app_palette.dart`), borda dos campos com contraste 3:1 e fontes de no mínimo 12 px nos componentes compartilhados. |
| Davi Santana Lóz | Coleções e regras de segurança do Firestore por UBS e por perfil de acesso (`docs/firestore.md`, `firestore.rules` e 63 testes no emulador). Integração dos PRs da semana na `develop` e ajuste do `firebase_core` para o Flutter 3.35.3. |
| Larissa Barbosa dos Santos | Validação das medidas pela OMS, com as tabelas oficiais offline (`lib/services/antropometria_oms.dart` e `docs/validacao-antropometrica-oms.md`), validadores de CPF e cadastro com sexo obrigatório, `Semantics` e calendário. |
| Lorena Reis Santos | Criança passada por todo o fluxo a partir de Dados da criança (registro, curva, histórico e edição preenchida). Relatório resumido da avaliação em texto, com botão de compartilhar (RF10). |
| Talita Santos das Virgens | Classificação nutricional pelos pontos de corte do SISVAN, com condutas, data de retorno e alerta de encaminhamento (`lib/services/classificacao.dart`). Curva de crescimento com a criança selecionada, contraste AA nos rótulos e respeito ao tamanho da fonte. |

## SEMANA 2 — TASKS DIFÍCEIS DO FRONT-END E REPOSITÓRIOS - 25/11/2026

| Integrante | Responsabilidade |
| --- | --- |
| Alexandre Afonso Silva Virgens | `AuthService` com login por e-mail e senha, recuperação de senha, logout e sessão mantida (PR #28). Tratamento de todos os erros do login e proteção contra enumeração de e-mails na recuperação (PR #31). Configuração do Authentication no Console e criação do banco Firestore (São Paulo, modo produção). |
| Davi Santana Lóz | Repositórios de crianças e avaliações (`lib/repositories/`), com uma versão em memória e outra com Firestore, e as telas lendo os dados pelos repositórios em vez do mock (PR #26). Login ligado ao Firestore pelo perfil do profissional, com o cache apagado ao sair (PR #35). Passo a passo do cadastro de profissionais (`docs/cadastro-de-profissionais.md`), contas de teste de cada papel, publicação das regras e dos índices, revisão e integração dos PRs da semana. |
| Larissa Barbosa dos Santos | Cadastro e avaliações salvos pelos repositórios: cadastro e edição com motivo obrigatório, UBS de Referência com as UBS da sessão, registro de medidas com edema, indicadores, classificação e retorno, e correção da avaliação pelo Histórico em até 15 minutos com auditoria. CPF da criança e edema no Firestore, com as regras atualizadas e publicadas (PR #42, na `develop` em 26/11). Diagrama de casos de uso (`docs/casos-de-uso.md`). |
| Lorena Reis Santos | Consultas e perfil por papel: Perfil com nome, papel, UBS e microárea reais, seletor de UBS para o médico, Lista e Início filtrados pela microárea do ACS (PR #39). |
| Talita Santos das Virgens | Z-score pela OMS integrado ao Resultado e à Curva de crescimento: Registro de medidas abre o Resultado com a classificação calculada, e a Curva usa as tabelas LMS da OMS 2006 (PR #30). Testes do Histórico (filtro por criança, vazio, atualização ao vivo, conteúdo do item e estados de erro, PR #38). Diagrama de classes (`docs/diagrama-de-classes.md`). Atualização do README.md e do CHANGELOG.md. |

## SEMANA 3 — TASKS DIFÍCEIS DO BACK-END E INTEGRAÇÃO - 01/12/2026

| Integrante | Responsabilidade |
| --- | --- |
| Alexandre Afonso Silva Virgens | Configuração do e-mail de redefinição de senha no Firebase. Registro dos testes do `FirebaseAuthService`, da Abertura e do logout e do problema de salvar sem internet (PR #53). |
| Davi Santana Lóz | Regras do Firestore: resumo da criança conferido com a avaliação real (PR #47), UBS desativada só para leitura (PR #51) e regras dentro do limite de 1000 expressões, que recusava salvar e corrigir avaliações (PR #55), com a publicação. Login exigido nas rotas protegidas (PR #50), cores do tema e fonte de 12 px no Login, Abertura e Início (PRs #48 e #49). Histórico geral agrupado por criança e edema no relatório PDF (PR #55). Lista única de pendências no `CONTEXTO_IA.md` (PR #52), teste do app de ponta a ponta no emulador e integração dos PRs. "Ver resultado" só depois de salvar a avaliação e também no Histórico e em Dados da criança, com o PDF só no Resultado. |
| Larissa Barbosa dos Santos | Cadastro e avaliações pelos repositórios integrados na `develop` (PR #42). |
| Lorena Reis Santos | Botão "Sincronizar" restaurado no Perfil (PR #41). |
| Talita Santos das Virgens | Uso offline em campo: cadastro e avaliação salvam sem internet, faixa de conexão e selo "Pendente de envio" no Histórico. Relatório da avaliação em PDF. Autor de cada avaliação no Histórico, idade, z-score e percentil em Dados da criança, logout no navegador e ajustes nos formulários e na Curva (PR #54). |

As tasks de cada integrante, o cronograma e o fluxo de branches estão detalhados no [`CONTEXTO_IA.md`](CONTEXTO_IA.md).

### Cronograma de entregas (às quartas-feiras; a final é na terça)

| Entrega | Data | Conteúdo |
| --- | --- | --- |
| 1 | 11/11/2026 | Tasks fáceis do front-end |
| 2 | 18/11/2026 | Modelos de dados e tasks fáceis do back-end |
| 3 | 25/11/2026 | Tasks difíceis do front-end e repositórios |
| 4 | 01/12/2026 | Tasks difíceis do back-end, integração e entrega final do app |

## Documentação (Unidade II)

| Artefato | Arquivo |
| --- | --- |
| Diagrama de casos de uso | [`docs/casos-de-uso.md`](docs/casos-de-uso.md) |
| Diagrama de classes (modelos de domínio) | [`docs/diagrama-de-classes.md`](docs/diagrama-de-classes.md) |
| Modelagem do banco (coleções, regras e mapeamento Dart ↔ Firestore) | [`docs/firestore.md`](docs/firestore.md) |
| Fluxo de navegação real | [`docs/fluxo-de-navegacao.md`](docs/fluxo-de-navegacao.md) |
| Registro de uso de IA | [`docs/uso-de-ia.md`](docs/uso-de-ia.md) |
| Escopo, EAP e sprints | [`docs/planejamento.md`](docs/planejamento.md) |
| Requisitos, personas e estudo de caso | [`docs/requisitos.md`](docs/requisitos.md), [`docs/personas.md`](docs/personas.md), [`docs/estudo-de-caso.md`](docs/estudo-de-caso.md) |
| Protótipos de baixa e alta fidelidade | [`docs/prototipoBaixaFidelidade.pdf`](docs/prototipoBaixaFidelidade.pdf), [`docs/prototipoAltaFidelidade.pdf`](docs/prototipoAltaFidelidade.pdf) |
| Histórico de prompts e decisões | [`CONTEXTO_IA.md`](CONTEXTO_IA.md) |

## Como rodar o aplicativo

No Windows, para abrir o emulador Android e executar o app, rode na raiz do repositório:

```powershell
.\rodar.cmd
```

Também é possível abrir `rodar.cmd` com dois cliques. O comando aguarda o Android iniciar e usa o emulador `Medium_Phone_API_37.0`; para outro dispositivo, passe `-Avd NOME_DO_EMULADOR`. Os caminhos dos SDKs vêm de `appnutrimirim/android/local.properties`, com preferência pela instalação local do Flutter 3.35.3 em `%TEMP%\nutrimirim-flutter-3.35.3`, quando disponível. Use `.\rodar.cmd -Verificar` para conferir a configuração sem iniciar o app.

Dentro da pasta `appnutrimirim/`:

```bash
flutter pub get
flutter run -d chrome   # no Windows, o desktop não compila sem o Visual Studio
flutter analyze
flutter test
```

Se o build web falhar procurando um pacote que saiu do `pubspec.yaml` (ex.: `share_plus`), rode `flutter clean` e depois `flutter pub get`.

Testes das regras do Firestore (precisam de Node 24.12+ e Java 21), dentro da pasta `firebase/`:

```bash
npm install
npm test
```

Publicar as regras no Firebase, a partir da `develop` atualizada (precisa de `firebase login` com acesso ao projeto):

```bash
npx firebase deploy --only firestore:rules --project app-nutrimirim
```

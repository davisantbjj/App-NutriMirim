# Planejamento do projeto

Escopo, Estrutura Analítica do Projeto (EAP) simplificada e planejamento em sprints do NutriMirim, feitos a partir das funcionalidades e dos requisitos ([`requisitos.md`](requisitos.md)), das personas ([`personas.md`](personas.md)) e do estudo de caso ([`estudo-de-caso.md`](estudo-de-caso.md)). Situação conferida no código em 01/12/2026.

## 1. Escopo do projeto

### Objetivo

Aplicativo móvel em **Flutter/Dart com Firebase** (Authentication e Cloud Firestore) para a vigilância nutricional de crianças de 0 a 5 anos nas UBS: o profissional cadastra a criança, registra peso e altura, e o app calcula o z-score pela OMS, classifica pelo SISVAN e acompanha o crescimento ao longo do tempo, inclusive em locais sem internet.

### Usuários (personas)

- **Agente Comunitário de Saúde (ACS)**: atende em visitas domiciliares, muitas vezes sem internet; precisa de um fluxo curto e de leitura fácil no sol.
- **Médico(a)**: pode atuar em mais de uma UBS; vê o detalhe técnico do cálculo.
- **Nutricionista**: acompanha a evolução e as condutas.
- **Administrador (master)**: responsável pelo app; cadastra UBS e profissionais.

### Dentro do escopo (entregue)

| Área | O que o app faz | Requisitos |
| --- | --- | --- |
| Acesso | Login por e-mail e senha, recuperação de senha, sessão mantida, logout que apaga os dados do aparelho; rotas protegidas | RNF04 (parcial) |
| Controle de acesso | 4 papéis (ACS, médico, nutricionista, master); cada profissional só vê e grava dados das UBS da própria lista; UBS desativada fica só para leitura | RF18, RNF04 |
| Cadastro da criança | Cadastro, edição e desativação com motivo; CPF opcional; responsável legal; UBS de referência | RF01 |
| Avaliação | Registro de peso, altura, posição, edema e data; validação de plausibilidade pela OMS | RF02, RF09 |
| Cálculo | z-score dos 4 indicadores pelas tabelas LMS da OMS 2006 | RF03 |
| Resultado | Semáforo, condutas, sugestão de retorno e alerta de encaminhamento | RF04, RF12, RF13, RF17 |
| Acompanhamento | Histórico por criança, Curva de crescimento da OMS, busca por nome ou CPF do responsável | RF05, RF06, RF11 |
| Correção auditada | Correção da avaliação em até 15 min pelo autor (o master sempre), com motivo e log; nada é apagado | RF14, RNF11 |
| Offline | Cadastro e avaliação salvos sem internet e enviados quando a rede volta; faixa "Sem internet" e selo "Pendente de envio" | RF07, RF08, RF16, RNF06, RNF09 |
| Relatório | Relatório da avaliação em PDF (salvar, imprimir ou compartilhar) | RF10 |
| Acessibilidade | Alto contraste, contraste AA testado, fonte mínima de 12 px, sem quebra de layout em 360 dp | RNF03, RNF07 |

### Fora do escopo (decidido pelo grupo)

- **RF15**: leitura do Cartão SUS pela câmera.
- **RF19**: consolidado de atendimentos do turno.
- **RNF04 (criptografia do banco local)**: o cache do Firestore no aparelho não é criptografado; ele é apagado no logout.
- **RNF12**: exportação no formato do e-SUS APS/SISVAN (o relatório é um PDF de leitura).
- Cadastro de UBS e de profissionais **dentro do app**: é feito pelo Console do Firebase ([`cadastro-de-profissionais.md`](cadastro-de-profissionais.md)).
- Abrir o app **pelo navegador** do zero sem internet (exigiria PWA com service worker).

### Restrições

- Stack obrigatória: Dart, Flutter (3.35.3) e Firebase.
- Prazo: 3 semanas de desenvolvimento (04/11 a 01/12/2026), com entregas semanais.
- Dados de teste sempre fictícios (LGPD).

## 2. EAP simplificada

```mermaid
flowchart TD
    P["NutriMirim"] --> E1["1. Gestão do projeto"]
    P --> E2["2. Design (Unidade I)"]
    P --> E3["3. Aplicativo Flutter"]
    P --> E4["4. Back-end Firebase"]
    P --> E5["5. Qualidade"]
    P --> E6["6. Documentação"]

    E1 --> E11["1.1 Escopo e sprints"]
    E1 --> E12["1.2 Divisão de tasks e branches"]
    E1 --> E13["1.3 Revisão e integração dos PRs"]

    E2 --> E21["2.1 Estudo de caso, pesquisa e personas"]
    E2 --> E22["2.2 Requisitos e CRUD"]
    E2 --> E23["2.3 Protótipos de baixa e alta fidelidade"]

    E3 --> E31["3.1 Telas e navegação (01 a 12)"]
    E3 --> E32["3.2 Modelos e repositórios"]
    E3 --> E33["3.3 Cálculo OMS e classificação SISVAN"]
    E3 --> E34["3.4 Curva, histórico e relatório PDF"]
    E3 --> E35["3.5 Uso offline e sincronização"]
    E3 --> E36["3.6 Tema e alto contraste"]

    E4 --> E41["4.1 Authentication"]
    E4 --> E42["4.2 Coleções do Firestore"]
    E4 --> E43["4.3 Regras de segurança e índices"]
    E4 --> E44["4.4 Contas e UBS de teste"]

    E5 --> E51["5.1 Testes de unidade e de widget"]
    E5 --> E52["5.2 Testes das regras no emulador"]
    E5 --> E53["5.3 Teste do app de ponta a ponta"]

    E6 --> E61["6.1 README e CHANGELOG"]
    E6 --> E62["6.2 Diagramas e modelagem do banco"]
    E6 --> E63["6.3 Registro de uso de IA"]
```

| Pacote | Entregáveis principais |
| --- | --- |
| 1. Gestão | Este documento; divisão de tasks e cronograma no [`CONTEXTO_IA.md`](../CONTEXTO_IA.md); PRs revisados na `develop` |
| 2. Design | `estudo-de-caso.md`, `pesquisa.md`, `benchmark.md`, `personas.md`, `requisitos.md`, `justificativa.md`, protótipos em PDF |
| 3. Aplicativo | `appnutrimirim/lib/` (telas, `repositories/`, `services/`, `theme/`, `widgets/`) |
| 4. Back-end | `firestore.rules`, `firestore.indexes.json`, projeto `app-nutrimirim`, [`firestore.md`](firestore.md) |
| 5. Qualidade | `appnutrimirim/test/` (534 testes) e `firebase/test/` (84 testes das regras) |
| 6. Documentação | `README.md`, `CHANGELOG.md`, [`casos-de-uso.md`](casos-de-uso.md), [`diagrama-de-classes.md`](diagrama-de-classes.md), [`fluxo-de-navegacao.md`](fluxo-de-navegacao.md), [`uso-de-ia.md`](uso-de-ia.md) |

## 3. Planejamento em sprints

Cada sprint termina com um **merge na `develop`** com `flutter analyze` e `flutter test` passando, e o grupo confere junto o que entrou (checkpoint semanal). Tasks "fáceis" mexem em poucos arquivos; as "difíceis" ligam várias partes do app. A divisão detalhada está no [`CONTEXTO_IA.md`](../CONTEXTO_IA.md) ("Divisão de tarefas" e "Cronograma").

| Sprint | Período | Meta | Principais entregas |
| --- | --- | --- | --- |
| 0 (Unidade I) | até 29/09/2026 | Entender o problema e desenhar o app | Estudo de caso, pesquisa, benchmark, personas, requisitos, CRUD, protótipos de baixa e alta fidelidade |
| 1 | 04/11 a 11/11/2026 | Projeto Flutter e tasks fáceis do front-end | Projeto `appnutrimirim/` com as telas do protótipo; barra inferior, `pt_BR`, seletor de sexo e calendário, Histórico abrindo a criança certa, busca sem acento |
| 2 | 12/11 a 18/11/2026 | Base de dados e tasks fáceis do back-end | Modelos com `id` e `DateTime`; Firebase configurado; coleções e regras do Firestore; validação pela OMS; classificação SISVAN; relatório em texto; alto contraste |
| 3 | 19/11 a 25/11/2026 | Repositórios e tasks difíceis do front-end | Repositórios (memória e Firestore); login com `AuthService` ligado ao perfil do profissional; z-score integrado ao Resultado e à Curva; perfil por papel; banco criado e regras publicadas |
| 4 | 26/11 a 01/12/2026 | Back-end difícil e integração | Cadastro e avaliações salvos com correção auditada; proteção de rotas; uso offline e sincronização; relatório em PDF; Histórico agrupado; regras dentro do limite de expressões; teste de ponta a ponta |
| Apresentação | 02/12 e 09/12/2026 | Defesa do projeto | Demonstração do app e arguição |

### Riscos acompanhados durante as sprints

| Risco | Como foi tratado |
| --- | --- |
| Uma task bloquear as outras (modelos, repositórios) | Prazos antecipados no meio da semana para as tasks que bloqueiam |
| Sem internet em campo | Gravação sem esperar a rede, leitura pelo cache e aviso de pendências (sprint 4) |
| Regras do Firestore recusarem o app | 84 testes das regras no emulador, incluindo o payload completo do app |
| Versão do Flutter diferente entre integrantes | Projeto fixado no Flutter 3.35.3; pacotes limitados ao que ele suporta |
| Dados reais em teste (LGPD) | Mock e contas de teste fictícios |

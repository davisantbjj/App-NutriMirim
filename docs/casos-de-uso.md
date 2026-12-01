# Diagrama de Casos de Uso

Atualizado em 01/12/2026 com as regras de negócio do aditivo que entraram no app e no Firestore até a entrega final: controle de acesso por papel e por UBS, UBS desativada, uso sem internet com sincronização, correção auditada e relatório em PDF.

O Mermaid não tem um tipo próprio para casos de uso, então o diagrama usa um fluxograma: os atores ficam fora do retângulo do sistema e cada caso de uso é uma elipse. As setas tracejadas marcam `<<include>>` (sempre acontece junto) e `<<extend>>` (só acontece em certa condição). Quando um ator se liga a um grupo inteiro, ele participa de todos os casos de uso daquele grupo.

```mermaid
flowchart LR
    PS["👤 Profissional de saúde<br/>(ACS, médico, nutricionista)"]
    MA["👤 Master"]
    FB["⚙️ Firebase<br/>(Auth e Firestore)"]
    MA -. herda tudo do .-> PS

    subgraph SIS["Sistema NutriMirim"]
        direction TB

        subgraph G1["Acesso"]
            direction TB
            UC01([Fazer login])
            UC02([Recuperar senha])
            UC03([Sair do app])
            UC04([Carregar perfil, papel e UBS])
        end

        subgraph G2["Crianças"]
            direction TB
            UC10([Cadastrar criança - RF01])
            UC11([Buscar por nome ou CPF - RF11])
            UC12([Consultar dados da criança])
            UC13([Editar dados da criança])
            UC14([Desativar cadastro])
        end

        subgraph G3["Avaliações"]
            direction TB
            UC20([Registrar avaliação - RF02])
            UC21([Validar medidas pela OMS])
            UC22([Calcular z-score - RF03])
            UC23([Classificar no semáforo - RF04])
            UC24([Mostrar micro-condutas - RF13])
            UC25([Sugerir data de retorno - RF17])
            UC26([Alertar encaminhamento - RF12])
            UC27([Corrigir avaliação em até 15 min - RF14])
            UC28([Excluir avaliação em até 15 min - RF14])
            UC29([Atualizar resumo da criança])
        end

        subgraph G4["Consultas"]
            direction TB
            UC30([Consultar histórico - RF05])
            UC31([Ver curva de crescimento - RF06])
            UC32([Gerar relatório em PDF - RF10])
            UC33([Ver perfil e alterar microárea - RF18])
            UC34([Escolher UBS ou ver toda a UBS - RF18])
        end

        subgraph G5["Uso sem internet"]
            direction TB
            UC60([Salvar no aparelho sem rede - RF07])
            UC61([Avisar falta de rede e pendências - RF16])
            UC62([Sincronizar pendências - RF08])
        end

        subgraph G6["Auditoria"]
            direction TB
            UC40([Informar motivo da alteração])
            UC41([Gravar log de auditoria - RNF11])
        end

        subgraph G7["Administração"]
            direction TB
            UC50([Gerenciar profissionais])
            UC51([Gerenciar e desativar UBS])
            UC52([Consultar logs de todas as UBS])
        end
    end

    PS --- G1
    PS --- G2
    PS --- UC20
    PS --- UC27
    PS --- UC28
    PS --- G4
    PS --- UC61
    MA --- G7
    UC62 --- FB
    UC01 --- FB

    UC01 -. include .-> UC04
    UC20 -. include .-> UC21
    UC20 -. include .-> UC22
    UC20 -. include .-> UC23
    UC20 -. include .-> UC29
    UC23 -. include .-> UC24
    UC23 -. include .-> UC25
    UC26 -. extend: z-score crítico ou edema .-> UC23
    UC60 -. extend: sem rede .-> UC10
    UC60 -. extend: sem rede .-> UC20
    UC60 -. extend: sem rede .-> UC27
    UC60 -. include .-> UC61
    UC62 -. extend: rede voltou .-> UC60

    UC13 -. include .-> UC40
    UC14 -. include .-> UC40
    UC27 -. include .-> UC40
    UC28 -. include .-> UC40
    UC40 -. include .-> UC41
```

## Regras de negócio

| Regra | Onde vale | Casos de uso |
| --- | --- | --- |
| Cada profissional só lê e grava dados das UBS da própria lista (`ubsIds`). O master acessa todas. | `firestore.rules` | Todos os de crianças e avaliações |
| Os papéis comuns (ACS, médico e nutricionista) têm as mesmas permissões no banco; no app, o ACS vê a própria microárea (com a opção "Ver toda a UBS"), o médico escolhe a UBS e médico, nutricionista e master veem o detalhe técnico do Resultado. | regras e telas | Todos do profissional, Escolher UBS |
| Telas depois do login exigem sessão: uma rota protegida aberta sem login (inclusive pelo endereço no navegador) mostra o Login. | `routes.dart` | Fazer login |
| Perfil ausente ou inativo em `profissionais/{uid}` não entra no app. | sessão e regras | Carregar perfil |
| UBS desativada fica só para leitura: não recebe cadastros nem avaliações, e só o master edita ou corrige o que já existe. | `firestore.rules` | Cadastrar, Editar, Registrar, Corrigir, Gerenciar UBS |
| Nada é apagado pelo app. A criança é desativada (`ativa: false`) e a avaliação é marcada como excluída (`excluida: true`). | regras e repositórios | Desativar cadastro, Excluir avaliação |
| Editar ou desativar uma criança e corrigir ou excluir uma avaliação exigem um motivo de 3 a 200 caracteres. | repositórios e regras | Informar motivo |
| Toda alteração grava, no mesmo lote, um log imutável em `alteracoes/{versao}` com quem alterou, quando, o motivo e os valores anteriores. | regras | Gravar log de auditoria |
| Só o autor corrige ou exclui uma avaliação, e só até 15 minutos depois do registro. O master pode a qualquer momento. | repositórios e regras | Corrigir e Excluir avaliação |
| A avaliação grava quem a fez (`profissionalId`, nome e papel), conferidos pelas regras com o perfil de quem está logado. | regras | Registrar avaliação, Consultar histórico |
| O resumo da criança (última situação e data) só muda junto com uma avaliação real e não volta para uma avaliação mais antiga. | regras (`getAfter`) | Atualizar resumo |
| Uma criança desativada não pode ser editada nem receber avaliação. | telas, repositórios e regras | Editar dados, Registrar avaliação |
| Uma avaliação precisa ter pelo menos um indicador (`pi`, `ei`, `pe` ou `imci`). | repositórios e regras | Registrar e Corrigir avaliação |
| Edema bilateral classifica como desnutrição aguda grave e tira os indicadores de peso do cálculo (OMS), no Resultado e no PDF. | classificação e relatório | Classificar, Gerar relatório |
| O CPF do responsável precisa ter 11 dígitos e dígito verificador válido. O telefone precisa ter 10 ou 11 dígitos. | validadores e regras | Cadastrar e Editar criança |
| Sem internet, cadastro, avaliação e correção ficam salvos no aparelho e o fluxo continua; o app avisa "Sem internet" e quantos registros aguardam envio, e marca a avaliação como "Pendente de envio" até o servidor confirmar. | repositórios e telas | Uso sem internet |
| Sair da conta apaga os dados do aparelho e só é permitido quando não há gravações pendentes. | sessão e Perfil | Sair do app |
| O profissional só altera a própria microárea. Nome, papel e UBS são definidos pelo master. | regras | Ver perfil, Gerenciar profissionais |
| O app não tem cadastro público de conta. Quem cria contas é o master. | Firebase Auth | Gerenciar profissionais |

## Situação no app

- Todos os casos de uso do profissional têm tela e estão ligados ao Firebase, menos **Desativar cadastro** e **Excluir avaliação**, que existem nos repositórios e nas regras (com testes), mas ainda não têm botão.
- **Gerenciar profissionais**, **Gerenciar UBS** e **Consultar logs de todas as UBS** são permitidos pelas regras, mas são feitos pelo Console do Firebase ([`cadastro-de-profissionais.md`](cadastro-de-profissionais.md)); não há tela no app.
- **Recuperar senha** envia o e-mail do Firebase; a senha nova é criada na página do Firebase (a tela 02C é ilustrativa).

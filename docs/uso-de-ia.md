# Registro de uso de IA

Como o grupo usou Inteligência Artificial Generativa (IAGen) no NutriMirim: ferramentas, prompts que deram melhor resultado, erros que a IA gerou e como cada um foi resolvido, e por que cada biblioteca foi escolhida. O registro completo, prompt a prompt, está na tabela "Registro de prompts" do [`CONTEXTO_IA.md`](../CONTEXTO_IA.md).

## 1. Como a IA foi usada

| Ferramenta | Quem usou | Para quê |
| --- | --- | --- |
| Claude Code (Claude Opus 5.5 e Sonnet 5.5) | Davi, Alexandre, Talita | Implementação das tasks, testes, revisão de código, regras do Firestore, divisão de tarefas e documentação |
| ChatGPT / Codex (GPT-5.6) | Larissa | Validação de CPF, pesquisa e implementação da referência da OMS, cadastro e avaliações |
| GitHub Copilot (VS Code) | Lorena | Telas de Dados da criança, Perfil e Lista, busca e consultas |

**Regras que o grupo combinou** (seção "Instrução para a IA" do `CONTEXTO_IA.md`):

- Toda IA lê o `CONTEXTO_IA.md` antes de começar e registra lá o que fez e o prompt usado. O arquivo funciona como memória compartilhada entre as ferramentas e os integrantes.
- Commits em português (`tipo: descrição`), uma branch por task a partir da `develop` e PR para a `develop`.
- **Quem commita é o integrante, com a própria conta**, depois de entender a mudança. A IA não faz commit nem push sem autorização.
- Toda mudança vem com testes, e `flutter analyze` e `flutter test` precisam passar antes do PR.
- Dados de teste sempre fictícios (LGPD).

## 2. Prompts mais eficientes

Os prompts que mais funcionaram tinham quatro coisas: **contexto** (ler o `CONTEXTO_IA.md`), **a task com o critério de pronto**, **a regra de negócio dita pelo grupo** e **o pedido de teste**.

| Padrão | Exemplo real (do registro) | Por que funcionou |
| --- | --- | --- |
| Dar o contexto e a task completa | "Leia o CONTEXTO_IA.md na raiz do projeto antes de começar e siga as regras dele. Sou o Alexandre [...] e minha task fácil de hoje (11/11) é: [...]" | A IA já sabia a stack, os padrões e o que não mexer, e entregou na primeira tentativa |
| Pedir o teste junto com a mudança | "Na Lista: fazer a busca ignorar acentos ('joao' encontra 'João'). Escrever testes da busca." | O critério de pronto virou teste automático e evitou regressão depois |
| Dizer a regra de negócio, sem deixar a IA decidir | "Serão 4 perfis de acesso: master, ACS, médico e nutricionista. Todos têm acesso a tudo, e o master tem uma opção a mais: cadastrar os usuários." · "O médico pode estar em mais de uma UBS." | As regras do Firestore saíram fiéis ao estudo de caso, com 63 testes no emulador já na 1ª versão |
| Pedir pesquisa em fonte oficial | "Essa validação de peso e altura por idade deve seguir a OMS [...] leia o contexto dos arquivos e vasculhe a internet" | Em vez de inventar limites, a IA usou as tabelas oficiais da OMS (`assets/oms/`) com a procedência documentada em `docs/validacao-antropometrica-oms.md` |
| Limitar o que a IA pode fazer sozinha | "Verifique e não publique nada antes de me avisar" · "nunca faça o commit" | O integrante revisa e commita com a própria conta |
| Pedir para testar o app de verdade | "Teste tudo e revise o código para ver se existe algum erro." | O teste de ponta a ponta no emulador achou o erro mais grave do projeto (seção 3, item 1), que os testes automáticos não pegavam |
| Pedir um plano antes do código | "Quero agora apenas o que precisa ser feito, o passo a passo e quanto tempo levaria" | O grupo priorizou o que cabia antes da entrega |
| Descrever o fluxo esperado, não a implementação | "Na parte de salvar a avaliação não precisa ter o 'Gerar relatório' ali. Outra coisa: também deveria salvar e depois aparecer o 'Ver resultado'. Essa opção de 'Ver resultado' também deveria estar na avaliação." | A IA mudou o fluxo (PDF só no Resultado, "Ver resultado" só depois de salvar e também nas avaliações salvas) sem o integrante precisar dizer quais telas ou widgets alterar |

## 3. Erros gerados pela IA e como o grupo resolveu

| # | Erro | Como foi percebido | Solução |
| --- | --- | --- | --- |
| 1 | **Regras do Firestore passavam do limite de 1000 expressões por requisição.** Com todos os campos que o app envia, salvar e corrigir avaliação eram recusados ("O servidor recusou a operação"). Os testes das regras passavam porque nenhum montava o payload completo. | Teste do app de ponta a ponta no emulador local (01/12) | Regras enxugadas sem tirar conferências (validação só do que pode mudar em cada operação); testes novos com o payload completo; regras republicadas (PR #55) |
| 2 | **Sem internet, salvar travava a tela em "Salvando…".** O repositório esperava a confirmação do servidor (`await lote.commit()`), que offline nunca chega. | Teste sem internet (registrado em 28/11) | `gravarSemEsperarRede` espera até 2 s e deixa a gravação na fila do Firestore; leituras usam o cache; faixa "Sem internet" e selo "Pendente de envio" (PR #54) |
| 3 | **Resumo da criança forjável.** As regras deixavam qualquer profissional da UBS mudar a "última situação" sem conferir com uma avaliação real. | Revisão de segurança das regras (26/11) | O resumo grava `ultimaAvaliacaoId`, e as regras conferem com `getAfter` que bate com a avaliação (PR #47) |
| 4 | **UBS desativada continuava aceitando edições e correções.** | Revisão das regras (26/11) | UBS desativada só para leitura, exceto para o master, com 5 testes (PR #51) |
| 5 | **Rotas protegidas abriam sem login** quando o endereço era digitado direto no navegador. | Revisão de código (26/11) | `Routes.gerar` e `Routes.gerarIniciais`; endereço protegido passa pela Abertura (PR #50, 9 testes) |
| 6 | **Erros fora do Firebase Auth deixavam o app parado na Abertura**, e a recuperação de senha revelava se um e-mail tinha conta. | Revisão do `AuthService` (24/11) | Todo erro vira `AuthException`, limite de 10 s ao restaurar a sessão e mensagem igual para e-mail com ou sem conta (PR #31) |
| 7 | **No navegador, entrar logo depois de sair falhava** ("Não foi possível carregar seu perfil"): o plugin web do Firestore não recria a instância depois do `terminate()`. | Uso no navegador (registrado nas pendências) | O logout recarrega a página no navegador (`recarregar_pagina.dart`) (PR #54) |
| 8 | **Relatório PDF ignorava o edema.** O Resultado mostrava "Desnutrição aguda grave", mas o PDF classificava só pela estatura. | Revisão de código depois do teste (01/12) | `RelatorioAvaliacao.edema`; com edema, o PDF mostra a desnutrição aguda grave em vermelho (PR #55) |
| 9 | **Histórico mostrava a mesma criança várias vezes**, um cartão por avaliação, parecendo crianças diferentes. Na 1ª correção, a IA fez o toque abrir o histórico, mas o fluxo combinado era abrir a última avaliação. | O integrante percebeu no uso (01/12) | Um cartão por criança; o toque abre os Dados da criança e o "Ver histórico" mostra as avaliações (PR #55) |
| 10 | **Pacote incompatível com a versão do Flutter do grupo.** As versões mais novas de alguns pacotes exigiam Flutter 3.44+ ou um Dart mais novo (`firebase_auth` 7.1.0, `image` 4.11+). | Falha de build no Flutter 3.35.3 | Versões fixadas no `pubspec.yaml` com o motivo comentado; regra no contexto de não atualizar pacotes além do suportado |
| 11 | **Build web quebrado depois de trocar o `share_plus` pelo `printing`**: o cache do build ainda procurava o pacote removido. | Teste do app (01/12) | `flutter clean`; a dica foi registrada no `README.md` |
| 12 | **Trabalho de outra pessoa desfeito ao resolver conflitos**: o PR #38 apagou duas linhas da tabela de prompts, e uma sessão de trabalho terminou com 122 arquivos marcados como excluídos no Git. | Revisão do diff no PR | Linhas restauradas no PR #39; arquivos restaurados antes do commit. Desde então, o integrante confere o `git diff` antes de commitar |
| 13 | **Arquivo salvo com BOM UTF-8** e linhas em branco que quebravam a tabela do contexto. | Revisão (25/11 e 26/11) | Corrigido nos PRs #33 e #45 |
| 14 | **Botões passando da borda do cartão em Dados da criança.** A IA colocou "Ver resultado" e "Ver histórico" no rodapé do cartão da última avaliação, que não tem margem lateral. Os testes de overflow passavam: nada estourava, os botões só encostavam e passavam da borda. | O integrante viu no celular (01/12) | Margem lateral no rodapé, texto dos botões que encolhe com fonte grande e um teste que confere se os botões ficam dentro do cartão (360 dp, fonte 1,3x e 2x) |
| 15 | **A IA fez além do pedido.** No redesenho do "Ver resultado", o agente de front-end também mudou o toque no cartão do Histórico (antes abria os Dados da criança, agora abre o resultado) e criou o botão "Voltar aos dados da criança". | Revisão do `git diff` antes do commit (01/12) | O integrante avaliou as mudanças e decidiu mantê-las; reforça a regra de conferir o diff antes de commitar |

**O que o grupo aprendeu:** os testes automáticos só pegam o que alguém pensou em testar. Os erros mais graves (1, 2 e 7) só apareceram quando o app foi usado de verdade: com o Firebase (ou o emulador), sem internet, saindo e entrando. Toda correção ganhou um teste para não voltar.

## 4. Bibliotecas escolhidas

| Biblioteca | Para quê | Por que esta |
| --- | --- | --- |
| `firebase_core` | Inicializar o Firebase no app | Obrigatória para qualquer serviço do Firebase (stack exigida pela disciplina) |
| `firebase_auth` (fixa em 7.0.1) | Login por e-mail e senha, recuperação de senha e sessão | Pacote oficial; a 7.1.0 exige Flutter 3.44+ |
| `cloud_firestore` | Banco de dados e uso offline | Pacote oficial; já traz o cache no aparelho e a fila de gravações sem rede (RF07, RF08), e as regras de segurança controlam o acesso por UBS e papel |
| `flutter_localizations` | Textos do sistema e calendário em português (`pt_BR`) | Parte do SDK do Flutter |
| `flutter_web_plugins` | Registro dos plugins (Firebase, impressão etc.) no navegador | Parte do SDK; pedido pelo `firebase_core` para rodar no Chrome |
| `pdf` | Montar o relatório da avaliação em PDF (RF10) | Gera o PDF no próprio aparelho, sem servidor e sem internet |
| `printing` | Abrir o PDF na tela de impressão do sistema | Um só código para salvar, imprimir ou compartilhar no Android, iOS e navegador; substituiu o `share_plus`, que só compartilhava texto |
| `image` (abaixo de 4.11) | Dependência do `pdf` | Limitada porque as versões novas exigem um Dart mais novo que o do Flutter 3.35.3 |
| `connectivity_plus` | Saber se o aparelho está sem rede (faixa "Sem internet") | Pacote mantido pela comunidade Flutter (plus plugins), funciona em todas as plataformas do projeto |
| `shared_preferences` | Guardar no aparelho a data da última sincronização | Simples para um valor pequeno, que não precisa ir para o banco |
| `web` | Recarregar a página no logout pelo navegador | Pacote oficial do Dart para acessar o navegador |
| `cupertino_icons` | Ícones do padrão do iOS | Vem no projeto padrão do Flutter |
| `flutter_test`, `flutter_lints` | Testes e análise estática | Parte do SDK; `flutter analyze` e `flutter test` são exigidos antes de cada PR |
| `firebase-tools`, `@firebase/rules-unit-testing` (Node, pasta `firebase/`) | Testar as regras do Firestore no emulador | Ferramentas oficiais; testam as regras sem tocar no banco real |

**O que foi evitado de propósito:** gerenciador de estado externo (Provider, Riverpod, Bloc). O app usa `StatefulWidget`, `ValueNotifier` e `Stream` dos repositórios, o que bastou para o tamanho do projeto e manteve o código fácil de explicar na apresentação.

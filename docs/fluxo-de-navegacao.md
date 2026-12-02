# Fluxo de navegação real do aplicativo

Como as telas se conectam no código, levantado em 01/12/2026 a partir de `lib/routes.dart` e de todas as chamadas `Navigator.pushNamed`, `pushReplacementNamed`, `pushNamedAndRemoveUntil` e `pop` das telas. A numeração (01 a 12) é a do protótipo de alta fidelidade.

## Rotas

| Nº | Tela | Rota | Arquivo | Exige login |
| --- | --- | --- | --- | --- |
| 01 | Abertura | `/` | `screens/splash_screen.dart` | não |
| 02 | Login | `/login` | `screens/auth/login_screen.dart` | não |
| 02A | Recuperação de senha (e-mail) | `/recuperar` | `screens/auth/recuperar_email_screen.dart` | não |
| 02B | E-mail enviado | `/recuperar/enviado` | `screens/auth/recuperar_enviado_screen.dart` | não |
| 02C | Nova senha | `/recuperar/nova-senha` | `screens/auth/recuperar_nova_senha_screen.dart` | não |
| 03 | Início | `/inicio` | `screens/home_screen.dart` | sim |
| 04 | Nova avaliação | `/avaliacao` | `screens/avaliacao/nova_avaliacao_screen.dart` | sim |
| 05 | Cadastro da criança (e edição) | `/avaliacao/cadastro` | `screens/avaliacao/cadastro_crianca_screen.dart` | sim |
| 06 | Registro de medidas (e correção) | `/avaliacao/medidas` | `screens/avaliacao/registro_medidas_screen.dart` | sim |
| 07 | Resultado | `/avaliacao/resultado` | `screens/avaliacao/resultado_screen.dart` | sim |
| 08 | Curva de crescimento | `/crianca/curva` | `screens/crianca/curva_crescimento_screen.dart` | sim |
| 09 | Histórico | `/historico` | `screens/historico_screen.dart` | sim |
| 10 | Dados da criança | `/crianca` | `screens/crianca/dados_crianca_screen.dart` | sim |
| 11 | Perfil profissional | `/perfil` | `screens/perfil_screen.dart` | sim |
| 12 | Lista de crianças | `/criancas` | `screens/crianca/lista_criancas_screen.dart` | sim |

**Proteção das rotas** (`Routes.gerar` e `Routes.gerarIniciais`): uma rota que exige login, aberta sem sessão, mostra o Login. No navegador, um endereço digitado direto (ex.: `/#/perfil`) passa antes pela Abertura, que restaura a sessão e liga os repositórios ao Firestore.

## Diagrama

```mermaid
flowchart TD
    S01["01 Abertura"] -->|sem sessão| L02["02 Login"]
    S01 -->|sessão ativa| H03["03 Início"]

    L02 -->|Entrar| H03
    L02 -->|Esqueci minha senha| R02A["02A Recuperação: e-mail"]
    R02A -->|Continuar| R02B["02B E-mail enviado"]
    R02B --> R02C["02C Nova senha"]
    R02C -->|volta e limpa a pilha| L02

    H03 -->|Lista de crianças| C12["12 Lista de crianças"]
    H03 -->|Nova avaliação| A04["04 Nova avaliação"]
    H03 -->|Histórico| H09["09 Histórico"]
    H03 -->|Configurações| P11["11 Perfil"]

    A04 -->|Vincular criança| C12
    A04 -->|Cadastrar nova criança| C05["05 Cadastro da criança"]

    C12 -->|toque na criança| D10["10 Dados da criança"]

    C05 -->|Salvar e continuar: cadastro novo| M06["06 Registro de medidas"]
    C05 -->|Salvar alterações: edição| D10

    M06 -->|Salvar avaliação| R07["07 Resultado"]
    M06 -->|Ver resultado: prévia| R07
    M06 -->|Editar cadastro da criança| C05
    M06 -->|sem criança: Selecionar criança| C12

    R07 -->|Ver curva de crescimento| G08["08 Curva de crescimento"]

    D10 -->|Editar dados| C05
    D10 -->|Curva de crescimento| G08
    D10 -->|Registrar avaliação| M06
    D10 -->|Ver histórico: só desta criança| H09

    H09 -->|toque no cartão da criança: geral| D10
    H09 -->|toque na avaliação: histórico da criança| D10
    H09 -->|lápis: corrigir avaliação| M06

    P11 -->|Sair da conta: limpa a pilha| L02
```

## Barra inferior

Presente nas telas depois do login (`widgets/bottom_nav.dart`), com 4 abas: **Início** (03), **Histórico** (09), **Avaliação** (04) e **Perfil** (11). Tocar numa aba volta até o Início que já está na pilha e abre a aba por cima dele, para o "voltar" sempre terminar no Início, sem acumular telas.

## Comportamentos que não aparecem no diagrama

- **Abertura** espera cerca de 2,5 s, baixa as tabelas da OMS (para o cálculo funcionar depois sem internet) e decide entre Login e Início pela sessão salva.
- **Cadastro novo** troca a tela (`pushReplacementNamed`) pelo Registro de medidas da criança criada; **edição** volta para os Dados da criança.
- **Salvar avaliação** troca o Registro de medidas pelo Resultado. **Salvar correção** (vinda do lápis do Histórico) só fecha a tela e volta ao Histórico.
- **Resultado** com z-score crítico abre o alerta de encaminhamento (RF12) num diálogo, assim que aparece.
- **Histórico** tem dois modos: o **geral** (pela barra ou pelo Início) mostra um cartão por criança com a última avaliação; o **de uma criança** (pelo "Ver histórico" dos Dados da criança) mostra cada avaliação, com o autor, o selo "Pendente de envio" e o lápis de correção.
- **Sair da conta** e a **nova senha** (02C) limpam a pilha inteira (`pushNamedAndRemoveUntil`), para o "voltar" não reabrir telas protegidas.
- **Relatório PDF** (botões no Registro de medidas e na Curva) abre a tela de impressão do sistema, não uma rota do app.
- **Faixa de conexão** ("Sem internet" / "Enviando") fica por cima de todas as telas (`MaterialApp.builder`), sem mudar a navegação.

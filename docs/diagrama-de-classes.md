# Diagrama de Classes (Modelos de Domínio)

Classes de `lib/data/models.dart`, `lib/repositories/` e `lib/services/`, como estão no código em 01/12/2026.

## Modelos de domínio

```mermaid
classDiagram
    direction LR

    class Sexo {
        <<enumeration>>
        masculino
        feminino
    }

    class Situacao {
        <<enumeration>>
        normal
        atencao
        risco
        abaixo
        +String label
        +Color color
        +Color textColor
        +Color background
    }

    class Responsavel {
        +String nome
        +String cpf
        +String telefone
        +String email
        +String cpfMascarado
    }

    class Crianca {
        +String id
        +String nome
        +Sexo sexo
        +String bairro
        +DateTime cadastradoEm
        +String endereco
        +String ubs
        +String? microarea
        +DateTime? nascimento
        +Responsavel? responsavel
        +bool ativa
        +String cpf
        +copyWith(...) Crianca
    }

    class Avaliacao {
        +String id
        +String criancaId
        +DateTime data
        +double pesoKg
        +double alturaCm
        +Situacao situacao
        +DateTime? criadoEm
        +String? profissionalId
        +String? profissionalNome
        +PapelProfissional? profissionalPapel
        +String? microarea
        +String? tipoMedida
        +Map~String, Indicador~ indicadores
        +bool desnutricao
        +String versaoTabelaOms
        +DateTime? retornoSugerido
        +bool excluida
        +bool? edema
        +bool pendenteEnvio
        +copyWith(...) Avaliacao
    }

    class Indicador {
        +String nome
        +double zScore
        +Situacao situacao
    }

    class PapelProfissional {
        <<enumeration>>
        master
        acs
        medico
        nutricionista
        +String sigla
    }

    class SessaoProfissional {
        +String uid
        +String nome
        +PapelProfissional papel
        +List~String~ ubsIds
        +String ubsAtualId
        +String? microarea
        +Map~String, String~ nomesUbs
        +bool master
        +String nomePapel
    }

    Crianca "1" o-- "0..1" Responsavel : responsável legal
    Crianca --> Sexo
    Crianca "1" <-- "0..*" Avaliacao : criancaId
    Avaliacao "1" *-- "1..4" Indicador : pi, ei, pe, imci
    Avaliacao --> Situacao
    Indicador --> Situacao
    Avaliacao --> PapelProfissional : papel do autor
    SessaoProfissional --> PapelProfissional
    SessaoProfissional "1" ..> "0..*" Avaliacao : registra como autor
```

## Repositórios

As telas só acessam os dados por `Repositorios.criancas` e `Repositorios.avaliacoes`. Cada interface tem duas implementações: a de memória é a padrão do app e dos testes, e a do Firestore é ativada depois do login.

```mermaid
classDiagram
    direction TB

    class CriancaRepository {
        <<interface>>
        +novoId() String
        +observarTodas() Stream~List~Crianca~~
        +porId(String id) Future~Crianca?~
        +observarPorId(String id) Stream~Crianca?~
        +buscar(String termo) Future~List~Crianca~~
        +cadastrar(Crianca crianca, String? ubsId) Future~void~
        +editar(Crianca crianca, String motivo) Future~void~
        +desativar(String id, String motivo) Future~void~
    }

    class AvaliacaoRepository {
        <<interface>>
        +novoId() String
        +observarTodas() Stream~List~Avaliacao~~
        +observarDe(String criancaId) Stream~List~Avaliacao~~
        +ultimaDe(String criancaId) Future~Avaliacao?~
        +registrar(Avaliacao avaliacao) Future~Avaliacao~
        +corrigir(Avaliacao avaliacao, String motivo) Future~void~
        +excluir(String id, String motivo) Future~void~
    }

    class Repositorios {
        <<static>>
        +CriancaRepository criancas
        +AvaliacaoRepository avaliacoes
        +SessaoProfissional? sessao
        +ValueListenable~int~ gravacoesPendentes
        +usarMemoria() BancoMemoria
        +usarFirestore(SessaoProfissional sessao) void
        +trocarUbsAtual(String ubsId) void
        +reiniciar() void
    }

    class CriancaRepositoryMemoria
    class AvaliacaoRepositoryMemoria
    class CriancaRepositoryFirestore {
        -SessaoProfissional sessao
        -FirebaseFirestore firestore
    }
    class AvaliacaoRepositoryFirestore {
        -SessaoProfissional sessao
        -FirebaseFirestore firestore
    }
    class BancoMemoria

    class RepositorioException {
        +String mensagem
    }
    class MotivoObrigatorio
    class NaoEncontrado
    class PrazoCorrecaoExpirado
    class PermissaoNegada
    class DadosInvalidos
    class EstadoInvalido

    CriancaRepository <|.. CriancaRepositoryMemoria
    CriancaRepository <|.. CriancaRepositoryFirestore
    AvaliacaoRepository <|.. AvaliacaoRepositoryMemoria
    AvaliacaoRepository <|.. AvaliacaoRepositoryFirestore

    Repositorios --> CriancaRepository
    Repositorios --> AvaliacaoRepository
    CriancaRepositoryMemoria --> BancoMemoria
    AvaliacaoRepositoryMemoria --> BancoMemoria

    RepositorioException <|-- MotivoObrigatorio
    RepositorioException <|-- NaoEncontrado
    RepositorioException <|-- PrazoCorrecaoExpirado
    RepositorioException <|-- PermissaoNegada
    RepositorioException <|-- DadosInvalidos
    RepositorioException <|-- EstadoInvalido

    CriancaRepository ..> RepositorioException : lança
    AvaliacaoRepository ..> RepositorioException : lança
```

## Serviços: acesso, cálculo e relatório

Regras do domínio que não ficam nos modelos: o login (`AuthService`), a sessão do profissional (`SessaoService`), o resultado nutricional (OMS + SISVAN) e o relatório em PDF.

```mermaid
classDiagram
    direction LR

    class AuthService {
        <<interface>>
        +UsuarioLogado? atual
        +restaurarSessao() Future~UsuarioLogado?~
        +entrar(String email, String senha) Future~UsuarioLogado~
        +recuperarSenha(String email) Future~void~
        +sair() Future~void~
    }
    class FirebaseAuthService
    class UsuarioLogado {
        +String uid
        +String email
    }

    class SessaoService {
        <<interface>>
        +carregar(UsuarioLogado usuario) Future~SessaoProfissional~
        +ligar(SessaoProfissional sessao) Future~void~
        +semRegistrosPendentes() Future~bool~
        +desligar() Future~void~
    }
    class SessaoServiceFirestore

    class ResultadoNutricional {
        +String criancaId
        +DateTime dataAvaliacao
        +int? idadeMeses
        +ClassificacaoAvaliacao classificacao
        +List~String~ condutas
        +DateTime? retorno
        +AlertaEncaminhamento? alerta
    }
    class ClassificacaoAvaliacao {
        +List~ClassificacaoIndicador~ indicadores
        +bool edema
        +ClassificacaoIndicador pior
        +Gravidade gravidade
        +Semaforo semaforo
    }
    class ClassificacaoIndicador {
        +String diagnostico
        +Gravidade gravidade
        +Semaforo semaforo
    }
    class AlertaEncaminhamento {
        +String titulo
        +String mensagem
    }

    class RelatorioAvaliacao {
        +String criancaNome
        +DateTime dataAvaliacao
        +double? pesoKg
        +double? alturaCm
        +ClassificacaoIndicador? classificacaoGeral
        +bool edema
        +List~IndicadorRelatorio~ indicadores
        +String texto
        +String nomeArquivo
    }

    AuthService <|.. FirebaseAuthService
    AuthService ..> UsuarioLogado : devolve
    SessaoService <|.. SessaoServiceFirestore
    SessaoService ..> SessaoProfissional : monta a partir de profissionais/uid
    ResultadoNutricional *-- ClassificacaoAvaliacao
    ResultadoNutricional o-- AlertaEncaminhamento : z-score crítico ou edema
    ClassificacaoAvaliacao *-- "1..4" ClassificacaoIndicador
    RelatorioAvaliacao o-- ClassificacaoIndicador
```

Funções principais (Dart puro, em `lib/services/`):

| Função | Arquivo | O que faz |
| --- | --- | --- |
| `TabelasOms.validar(...)` | `antropometria_oms.dart` | Calcula os z-scores dos 4 indicadores pelas tabelas LMS da OMS 2006 e confere a plausibilidade (RF02, RF03) |
| `classificarAvaliacao(zScores, edema:)` | `classificacao.dart` | Classifica cada indicador pelo SISVAN e define a gravidade e o semáforo (RF04) |
| `microCondutas`, `sugerirRetorno`, `alertaEncaminhamento` | `classificacao.dart` | Condutas por faixa (RF13), data de retorno (RF17) e alerta de encaminhamento (RF12) |
| `montarResultadoNutricional(...)` | `resultado_nutricional.dart` | Junta validação e classificação no resultado da tela 07 |
| `montarRelatorioAvaliacao(...)`, `gerarPdfRelatorio(...)` | `relatorio_avaliacao.dart`, `relatorio_pdf.dart` | Relatório da avaliação em texto e em PDF (RF10) |
| `gravarSemEsperarRede(...)` | `repositories/firestore/offline.dart` | Grava sem travar a tela quando não há rede (RF07, RF08) |

## Observações

- `Crianca.ubs` guarda o nome da UBS para exibir na tela. No Firestore é gravado o id (`ubsId`), que vem da sessão (`SessaoProfissional.ubsAtualId`).
- `Avaliacao.criancaId` é a associação com `Crianca`: uma criança tem zero ou mais avaliações, e cada avaliação pertence a uma única criança.
- `Avaliacao.indicadores` usa as chaves fixas `pi` (peso/idade), `ei` (estatura/idade), `pe` (peso/estatura) e `imci` (IMC/idade). O repositório exige pelo menos uma delas.
- `profissionalId`, `profissionalNome`, `profissionalPapel`, `microarea` e `criadoEm` são preenchidos pelo repositório a partir da sessão, e não pela tela.
- `Avaliacao.pendenteEnvio` não é gravado no banco: vem do `hasPendingWrites` do Firestore e marca a avaliação salva no aparelho que o servidor ainda não confirmou (selo "Pendente de envio").
- `Avaliacao.edema` é nulo nas avaliações antigas (antes do campo existir) e conta como ausente.
- Não existe uma classe `Ubs` nem uma classe `Profissional` no Dart. Esses dados ficam no Firestore e chegam ao app pela `SessaoProfissional`.

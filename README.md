# Agenda CLI

CLI de agenda de contatos em Elixir, construída com funções puras, recursão de cauda, pattern matching e o pipe operator (`|>`).

## Requisitos

- Elixir `>= 1.14`
- Erlang/OTP `>= 25`

## Compilação

```bash
mix deps.get
mix escript.build
```

Isso gera o executável `agenda` (ou `agenda.bat` no Windows) na raiz do projeto.

## Uso

```bash
./agenda
```

O arquivo `contacts.json` é criado automaticamente no diretório onde o executável for executado.

## Comandos

| Comando | Descrição |
|---|---|
| `add --name <v> --company <v> --phone <v> --email <v>` | Adiciona um contato |
| `edit <id> [--name/--company/--phone/--email] <valor>` | Edita campos de um contato |
| `del <id>` | Remove um contato pelo ID |
| `show <id>` | Exibe um contato pelo ID |
| `list` | Lista todos os contatos |
| `search [--name/--phone/--email] <valor>` | Busca parcial e case-insensitive |
| `exit` | Encerra o programa |

## Exemplos

```
> add --name "João Silva" --company "ACME Corp" --phone "11999990000" --email "joao@acme.com"
Contato adicionado com sucesso!

> list
─────────────────────────────
ID:       1746200000000
Nome:     João Silva
Empresa:  ACME Corp
Telefone: 11999990000
Email:    joao@acme.com

> search --name joão
─────────────────────────────
ID:       1746200000000
Nome:     João Silva
...

> edit 1746200000000 --phone "11888880000"
Contato atualizado.

> del 1746200000000
Contato removido.

> exit
Até logo!
```

## Arquitetura

```
lib/
├── agenda_cli.ex           # Ponto de entrada: main/1, loop interativo, parse_search/1
└── agenda_cli/
    ├── contacts.ex         # Funções puras: add, delete, edit, search
    └── store.ex            # I/O: load/0, save/1 (lê/escreve contacts.json)
```

### Decisões de design

- **Estado imutável**: o loop passa a lista de contatos como argumento a cada iteração (tail recursion), sem variáveis globais.
- **ID por timestamp**: `System.system_time(:millisecond)` garante unicidade sem contador global.
- **Parse de flags**: `parse_tokens/2` + `collect_value/2` são tail-recursive e suportam valores com espaços (ex.: `--name "João Silva"`).
- **Persistência**: `Jason` serializa/deserializa o estado em `contacts.json` a cada mutação.

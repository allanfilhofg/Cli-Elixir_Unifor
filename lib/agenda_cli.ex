defmodule AgendaCli do
  alias AgendaCli.{Contacts, Store}

  def main(_args) do
    IO.puts("""
    ╔══════════════════════════╗
    ║      Agenda de Contatos  ║
    ╚══════════════════════════╝
    Comandos disponíveis:
      add --name <v> --company <v> --phone <v> --email <v>
      edit <id> [--name/--company/--phone/--email] <valor>
      del <id>
      show <id>
      list
      search [--name/--phone/--email] <valor>
      exit
    """)

    Store.load() |> loop()
  end

  # Interpreta a parte após "search ", retornando uma tupla {:campo, valor}
  def parse_search("--name " <> value), do: {:name, String.trim(value)}
  def parse_search("--phone " <> value), do: {:phone, String.trim(value)}
  def parse_search("--email " <> value), do: {:email, String.trim(value)}
  def parse_search(value), do: {:name, String.trim(value)}

  # Loop interativo com tail recursion — o estado (contacts) é passado como argumento
  defp loop(contacts) do
    case IO.gets("> ") do
      :eof ->
        IO.puts("Saindo...")

      {:error, reason} ->
        IO.puts("Erro de leitura: #{reason}")

      input ->
        input
        |> String.trim()
        |> dispatch(contacts)
        |> loop()
    end
  end

  defp dispatch("exit", _contacts) do
    IO.puts("Até logo!")
    System.halt(0)
  end

  defp dispatch("list", contacts) do
    print_contacts(contacts)
    contacts
  end

  defp dispatch("add " <> rest, contacts) do
    attrs = rest |> String.trim() |> parse_flags()

    contacts
    |> Contacts.add(attrs)
    |> Store.save()
    |> tap(fn _ -> IO.puts("Contato adicionado com sucesso!") end)
  end

  defp dispatch("del " <> id_str, contacts) do
    case Integer.parse(String.trim(id_str)) do
      {id, ""} ->
        contacts
        |> Contacts.delete(id)
        |> Store.save()
        |> tap(fn _ -> IO.puts("Contato removido.") end)

      _ ->
        IO.puts("ID inválido. Use apenas números inteiros.")
        contacts
    end
  end

  defp dispatch("show " <> id_str, contacts) do
    case Integer.parse(String.trim(id_str)) do
      {id, ""} ->
        contacts
        |> Enum.find(fn c -> c.id == id end)
        |> print_contact()

      _ ->
        IO.puts("ID inválido. Use apenas números inteiros.")
    end

    contacts
  end

  defp dispatch("edit " <> rest, contacts) do
    case String.split(String.trim(rest), " ", parts: 2) do
      [id_str, flags_str] ->
        case Integer.parse(id_str) do
          {id, ""} ->
            attrs = parse_flags(flags_str)

            contacts
            |> Contacts.edit(id, attrs)
            |> Store.save()
            |> tap(fn _ -> IO.puts("Contato atualizado.") end)

          _ ->
            IO.puts("ID inválido. Use apenas números inteiros.")
            contacts
        end

      [_] ->
        IO.puts("Uso: edit <id> [--name/--company/--phone/--email] <valor>")
        contacts
    end
  end

  defp dispatch("search " <> rest, contacts) do
    rest
    |> String.trim()
    |> parse_search()
    |> then(&Contacts.search(contacts, &1))
    |> print_contacts()

    contacts
  end

  defp dispatch("", contacts), do: contacts

  defp dispatch(unknown, contacts) do
    IO.puts("Comando desconhecido: \"#{unknown}\". Digite 'exit' para sair.")
    contacts
  end

  # Converte uma string de flags "--name João --company ACME" em um mapa de átomos
  defp parse_flags(args_str) do
    args_str
    |> String.split()
    |> parse_tokens(%{})
  end

  # Tail-recursive: consome a lista de tokens construindo o mapa de atributos
  defp parse_tokens([], acc), do: acc

  defp parse_tokens(["--name" | rest], acc) do
    {val, remaining} = collect_value(rest, [])
    parse_tokens(remaining, Map.put(acc, :name, val))
  end

  defp parse_tokens(["--company" | rest], acc) do
    {val, remaining} = collect_value(rest, [])
    parse_tokens(remaining, Map.put(acc, :company, val))
  end

  defp parse_tokens(["--phone" | rest], acc) do
    {val, remaining} = collect_value(rest, [])
    parse_tokens(remaining, Map.put(acc, :phone, val))
  end

  defp parse_tokens(["--email" | rest], acc) do
    {val, remaining} = collect_value(rest, [])
    parse_tokens(remaining, Map.put(acc, :email, val))
  end

  defp parse_tokens([_unknown | rest], acc), do: parse_tokens(rest, acc)

  # Coleta tokens até encontrar o próximo flag (--) ou o fim da lista
  defp collect_value([], acc) do
    {acc |> Enum.reverse() |> Enum.join(" "), []}
  end

  defp collect_value(["--" <> _ | _] = rest, acc) do
    {acc |> Enum.reverse() |> Enum.join(" "), rest}
  end

  defp collect_value([token | rest], acc) do
    collect_value(rest, [token | acc])
  end

  defp print_contacts([]) do
    IO.puts("Nenhum contato encontrado.")
  end

  defp print_contacts(contacts) do
    Enum.each(contacts, &print_contact/1)
  end

  defp print_contact(nil) do
    IO.puts("Contato não encontrado.")
  end

  defp print_contact(contact) do
    IO.puts("""
    ─────────────────────────────
    ID:       #{contact.id}
    Nome:     #{contact.name}
    Empresa:  #{contact.company}
    Telefone: #{contact.phone}
    Email:    #{contact.email}\
    """)
  end
end

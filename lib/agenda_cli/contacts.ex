defmodule AgendaCli.Contacts do
  def add(contacts, attrs) do
    contact = %{
      id: System.system_time(:millisecond),
      name: Map.get(attrs, :name, ""),
      company: Map.get(attrs, :company, ""),
      phone: Map.get(attrs, :phone, ""),
      email: Map.get(attrs, :email, "")
    }

    contacts ++ [contact]
  end

  def delete(contacts, id) do
    Enum.reject(contacts, fn c -> c.id == id end)
  end

  def edit(contacts, id, attrs) do
    Enum.map(contacts, fn c ->
      if c.id == id, do: Map.merge(c, attrs), else: c
    end)
  end

  def search(contacts, {:name, value}) do
    filter_by(contacts, :name, value)
  end

  def search(contacts, {:phone, value}) do
    filter_by(contacts, :phone, value)
  end

  def search(contacts, {:email, value}) do
    filter_by(contacts, :email, value)
  end

  defp filter_by(contacts, field, value) do
    lower = String.downcase(value)

    Enum.filter(contacts, fn c ->
      c
      |> Map.get(field, "")
      |> String.downcase()
      |> String.contains?(lower)
    end)
  end
end

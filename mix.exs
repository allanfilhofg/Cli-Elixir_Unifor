defmodule AgendaCli.MixProject do
  use Mix.Project

  def project do
    [
      app: :agenda_cli,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      escript: [main_module: AgendaCli, name: "agenda"],
      deps: deps()
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp deps do
    [{:jason, "~> 1.3"}]
  end
end

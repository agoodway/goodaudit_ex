defmodule GoodauditEx.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/agoodway/goodaudit_ex"

  def project do
    [
      app: :goodaudit_ex,
      version: @version,
      elixir: "~> 1.17",
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      description: description(),
      package: package(),
      name: "GoodauditEx",
      source_url: @source_url,
      docs: docs(),
      dialyzer: [
        plt_file: {:no_warn, "priv/plts/dialyzer.plt"},
        plt_add_apps: [:ex_unit]
      ]
    ]
  end

  def cli do
    [
      preferred_envs: [check: :test, precommit: :test]
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp description do
    "Elixir client for the GoodAudit API: audit logging, checkpoints, verification, " <>
      "taxonomies, and action mappings."
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      # lib/goodaudit_ex/schemas.ex compiles its structs from openapi.json
      files: ~w(lib openapi.json mix.exs README.md LICENSE .formatter.exs)
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md", LICENSE: [title: "License"]],
      source_ref: "v#{@version}",
      groups_for_modules: [
        Schemas: [~r/^GoodauditEx\.Schemas/]
      ]
    ]
  end

  defp aliases do
    [
      check: [
        "compile --warnings-as-errors",
        "deps.unlock --unused",
        "format --check-formatted",
        "credo --strict",
        "doctor",
        "dialyzer",
        "test"
      ],
      precommit: ["check"]
    ]
  end

  defp deps do
    [
      {:req, "~> 0.5"},
      {:jason, "~> 1.4"},
      {:mimic, "~> 2.0", only: :test},

      # Docs
      {:ex_doc, "~> 0.40.4", only: :dev, runtime: false},

      # Code Quality
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:doctor, "~> 0.21", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false}
    ]
  end
end

defmodule ShadowWeave.MixProject do
  use Mix.Project

  def project do
    [
      app: :shadow_weave,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger, :eex, :observer, :wx, :runtime_tools]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:credo, "~> 1.6", only: [:dev, :test], runtime: false},
      {:thousand_island, "~> 1.0"},
      {:jason, "~> 1.4"}
    ]
  end
end

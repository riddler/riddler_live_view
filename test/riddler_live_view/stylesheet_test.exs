defmodule RiddlerLiveView.StylesheetTest do
  @moduledoc """
  The one opt-in stylesheet: that it ships in the package, alone, and that
  it lays a row out and does nothing else - it selects only on the
  attributes a row and a weighted element already carry, and sets only the
  properties a row's layout needs.
  """

  use ExUnit.Case, async: true

  @static Path.expand("../../priv/static", __DIR__)
  @file_name "riddler_live_view.css"

  # The properties a row's layout needs: the row as a flex container, each
  # weighted element's share of it, and nothing that colours, sizes text or
  # spaces anything.
  @properties ~w(display flex-basis min-width flex-grow)

  defp css do
    @static
    |> Path.join(@file_name)
    |> File.read!()
    |> String.replace(~r{/\*.*?\*/}s, "")
  end

  # Sabotage: add a second file under priv/static - goes red.
  test "it is the one file under priv/static" do
    assert File.ls!(@static) == [@file_name]
  end

  # Sabotage: drop "priv" from the package's files list - goes red.
  test "the package ships it" do
    files = Mix.Project.config()[:package][:files]
    assert "priv" in files
  end

  # Sabotage: add `color: red;` to the row rule - goes red.
  test "it sets only the properties a row's layout needs" do
    declared =
      ~r/([a-z-]+)\s*:[^;{}]*;/
      |> Regex.scan(css(), capture: :all_but_first)
      |> List.flatten()
      |> Enum.uniq()
      |> Enum.sort()

    assert declared == Enum.sort(@properties)
  end

  # Sabotage: add a rule selecting `.riddler-screen` - goes red.
  test "it selects only on a row and the weighted elements inside it" do
    selectors =
      ~r/([^{}]+)\{/
      |> Regex.scan(css(), capture: :all_but_first)
      |> List.flatten()
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&String.starts_with?(&1, "@"))

    assert selectors != []

    row = ~s([data-riddler-element="row"])

    for selector <- selectors do
      assert selector == row or
               Regex.match?(
                 ~r/\A\[data-riddler-element="row"\] > \[data-riddler-weight(="\d+")?\]\z/,
                 selector
               ),
             "unexpected selector: #{selector}"
    end
  end

  # Sabotage: change the media query to (max-width: 60em) - goes red.
  test "it stacks a row's elements under one width, and has no other at-rule" do
    assert Regex.scan(~r/@[a-z-]+[^{]*/, css()) |> List.flatten() |> Enum.map(&String.trim/1) ==
             ["@media (max-width: 40em)"]
  end
end

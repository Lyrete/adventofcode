defmodule Day1 do
  @example """
  57
  57
  55
  57
  76
  78
  57
  45
  43
  78
  43
  76
  43
  78
  57
  45
  57
  76
  43
  43
  76
  """

  def solve(string) do
    sorted =
      string
      |> String.trim()
      |> String.split("\n")
      |> Enum.frequencies()
      |> Enum.sort_by(&elem(&1, 1), :desc)

    sorted
    |> Enum.slice(0..2)
    |> Enum.product_by(fn {num, _freq} -> elem(Integer.parse(num), 0) end)
    |> IO.inspect()

    sorted
    |> Enum.slice(-3..-1)
    |> Enum.product_by(fn {num, _freq} -> elem(Integer.parse(num), 0) end)
    |> IO.inspect()
  end

  def out() do
    IO.puts("Example should be 186276:")

    @example
    |> Day1.solve()

    IO.puts("Part 1:")

    File.read!("data/1.txt")
    |> Day1.solve()
  end
end

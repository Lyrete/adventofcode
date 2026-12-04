defmodule Solver do
  @day 4
  @example """
  rro??
  ?g
  ?g???
  ??r?????
  ??g?
  ??
  yy?v?o
  ???v
  b?g??
  ?y??v?or
  ????r?o
  ??
  ?????
  ?r??v?r
  """

  @wildcard "?"

  def minimal([]), do: 0

  def minimal(input) do
    n = length(input)
    # halts on first hit
    Enum.find(1..n, n, fn d -> compatible?(input, d) end)
  end

  defp compatible?(input, d) do
    result =
      input
      |> Enum.with_index()
      |> Enum.reduce_while(%{}, fn
        {@wildcard, _i}, acc ->
          {:cont, acc}

        {x, i}, acc ->
          r = rem(i, d)

          case Map.fetch(acc, r) do
            # same concrete value: fine
            {:ok, ^x} -> {:cont, acc}
            # two different values: invalid
            {:ok, _} -> {:halt, :conflict}
            :error -> {:cont, Map.put(acc, r, x)}
          end
      end)

    result != :conflict
  end

  def solve_line(string) do
    string |> String.graphemes() |> Solver.minimal()
  end

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    p1 =
      string
      |> String.trim()
      |> String.split("\n")
      |> Enum.map(fn x -> Solver.solve_line(x) end)
      |> Enum.sum()

    p2 =
      string
      |> String.replace("\n", "")
      |> Solver.solve_line()

    %{p1: p1, p2: p2}
  end

  def out() do
    ex_res =
      @example
      |> Solver.solve()

    IO.puts("Example:")
    IO.puts("#{ex_res.p1}, #{ex_res.p2}")

    real_res =
      File.read!("data/#{@day}.txt")
      |> Solver.solve()

    IO.puts("Real input:")
    IO.puts("#{real_res.p1}, #{real_res.p2}")
  end
end

Solver.out()

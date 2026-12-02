defmodule Solver do
  @day 2
  @waypoints %{
    "r" => 1,
    "o" => 2,
    "y" => 3,
    "g" => 4,
    "b" => 5,
    "v" => 6
  }
  @rank %{"r" => 0, "v" => 1, "b" => 2, "g" => 3, "y" => 4, "o" => 5}
  @example """
  roygbvroygbvroygbv
  """

  def get_dist(graph_enum) do
    graph_enum
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn x ->
      diff = @waypoints[Enum.at(x, 1)] - @waypoints[Enum.at(x, 0)]
      if diff <= 0, do: 6 + diff, else: diff
    end)
    |> Enum.sum()
  end

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    p1 =
      string
      |> String.trim()
      |> then(&("r" <> &1))
      |> String.graphemes()
      |> Solver.get_dist()

    p2 =
      string
      |> String.trim()
      |> String.graphemes()
      |> Enum.frequencies()
      |> Enum.sort_by(fn {key, _amt} -> Map.fetch!(@rank, key) end)
      |> Enum.map(fn {key, amt} -> if key == "r", do: {key, amt}, else: {key, amt - 1} end)
      |> Enum.map_reduce(0, fn {key, amt}, acc -> {key, amt * 6 + acc} end)
      |> then(fn {chars, loops} -> Solver.get_dist(chars) + loops end)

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

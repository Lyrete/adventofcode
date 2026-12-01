defmodule Solver do
  @day 0
  @example """
  <EXAMPLE HERE>
  """

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    string
    |> String.trim()
    |> String.split("\n")

    %{p1: 0, p2: 0}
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

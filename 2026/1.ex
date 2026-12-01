example = """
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

defmodule Solver do
  def solve(string) do
    sorted = string
    |> String.trim()
    |> String.split("\n")
    |> Enum.frequencies()
    |> Enum.sort_by(&elem(&1, 1), :desc)

    sorted
    |> Enum.slice(0..2)
    |> Enum.map(fn {num, _freq} -> elem(Integer.parse(num), 0) end)
    |> Enum.product()
    |> IO.inspect()

    sorted
    |> Enum.slice(-3..-1)
    |> Enum.map(fn {num, _freq} -> elem(Integer.parse(num), 0) end)
    |> Enum.product()
    |> IO.inspect()
  end
end

IO.puts("Example should be 186276:")

example
  |> Solver.solve()

IO.puts("Part 1:")

File.read!("data/1.txt")
  |> Solver.solve()

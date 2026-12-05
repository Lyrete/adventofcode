defmodule Solver do
  @day 5
  @example """
  [9] [*9] [/2] [1->9] [oct] [bksp]
  """
  @max 9999

  # "at most 4 digits"
  defp valid?(v), do: v >= 0 and v <= @max

  # Expected output for example at depth 3 is 4268

  defp calc(op, prev_value) do
    case op do
      {:mul, num} ->
        prev_value * num

      {:div, num} ->
        div(prev_value, num)

      {:oct, _} ->
        prev_value |> Integer.to_string(8) |> String.to_integer()

      {:add, num} ->
        prev_value * 10 + num

      {:swap, {from, to}} ->
        prev_value
        |> Integer.to_string()
        |> String.replace(from, to)
        |> String.to_integer()
    end
  end

  def find_result_for_depth(_ops, limit) when limit <= 0, do: 0

  def find_result_for_depth(ops, limit) do
    {seen, _frontier} =
      Enum.reduce(1..limit, {MapSet.new([0]), MapSet.new([0])}, fn _, {seen, frontier} ->
        next =
          Enum.reduce(frontier, MapSet.new(), fn value, acc ->
            Enum.reduce(ops, acc, fn op, acc ->
              new_value = calc(op, value)

              if valid?(new_value) do
                MapSet.put(acc, new_value)
              else
                acc
              end
            end)
          end)
          |> MapSet.difference(seen)

        {MapSet.union(seen, next), next}
      end)

    Enum.sum(seen)
  end

  def get_ops(string) do
    for "[" <> part <- string |> String.split(" ") do
      op_str = part |> String.trim_trailing("]")

      case op_str do
        "*" <> <<num>> -> {:mul, num - ?0}
        "/" <> <<num>> -> {:div, num - ?0}
        "oct" -> {:oct, :none}
        "bksp" -> {:div, 10}
        <<a::binary-size(1), "->", b::binary-size(1)>> -> {:swap, {a, b}}
        <<num>> -> {:add, num - ?0}
      end
    end
  end

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    p1 =
      string
      |> String.trim()
      |> get_ops()
      |> find_result_for_depth(3)

    p2 =
      string
      |> String.trim()
      |> get_ops()
      |> find_result_for_depth(100)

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

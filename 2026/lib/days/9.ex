defmodule Day9 do
  @day 9
  @example """
  F-7#F7
  L.....
  F..JF.
  L..7..
  F.....
  L-J#LJ
  """

  @dirs %{w: {-1, 0}, n: {0, -1}, e: {1, 0}, s: {0, 1}}

  # Side is closed, either a wall or not connected
  @w_closed ~w(# | J 7)
  @n_closed ~w(# - J L)
  @e_closed ~w(# | F L)
  @s_closed ~w(# - F 7)

  # Open if connected
  @w_open ~w(- F L)
  @n_open ~w(| F 7)
  @e_open ~w(- J 7)
  @s_open ~w(| L J)

  @opens %{
    "|" => [:n, :s],
    "-" => [:w, :e],
    "F" => [:e, :s],
    "7" => [:w, :s],
    "L" => [:n, :e],
    "J" => [:n, :w],
    "#" => []
  }

  @pipes ~w(| - F 7 L J)

  # Place the pipe in grid, error out if no longer a full loop
  defp place(grid, pos, pipe, nbs, total) do
    grid = Map.put(grid, pos, pipe)

    if consistent?(pipe, nbs) and loop_ok?(grid, pos, total),
      do: {:ok, grid},
      else: :error
  end

  # Check that the loop is either open or takes up the whole grid
  defp loop_ok?(grid, pos, total) do
    [dir | _] = @opens[grid[pos]]

    case trace(grid, pos, pos, add(pos, @dirs[dir]), 1) do
      :open -> true
      len -> len == total
    end
  end

  defp trace(_grid, start, _prev, start, len), do: len

  defp trace(grid, start, prev, cur, len) do
    case Map.get(grid, cur) do
      pipe when pipe in @pipes ->
        next =
          @opens[pipe]
          |> Enum.map(&add(cur, @dirs[&1]))
          |> Enum.find(&(&1 != prev))

        trace(grid, start, cur, next, len + 1)

      _ ->
        :open
    end
  end

  def add({x1, y1}, {x2, y2}), do: {x1 + x2, y1 + y2}

  # Neighbours in clockwise order around, starting from left: {w, n, e, s}
  def infer({w, n, e, s}) do
    cond do
      (w in @w_closed and e in @e_closed) or (n in @n_open and s in @s_open) -> "|"
      (n in @n_closed and s in @s_closed) or (w in @w_open and e in @e_open) -> "-"
      (w in @w_closed and n in @n_closed) or (s in @s_open and e in @e_open) -> "F"
      (n in @n_closed and e in @e_closed) or (w in @w_open and s in @s_open) -> "7"
      (w in @w_closed and s in @s_closed) or (n in @n_open and e in @e_open) -> "L"
      (s in @s_closed and e in @e_closed) or (w in @w_open and n in @n_open) -> "J"
      true -> "."
    end
  end

  def get_print_time(grid) do
    grid |> Enum.reduce(0, fn {coord, val}, acc -> acc + runtime(val) * multiplier(coord) end)
  end

  def multiplier({x, y}) do
    1 + y + x * 1000
  end

  defp neighbours(grid, {x, y}, limits) do
    {
      get_at(grid, {x - 1, y}, limits),
      get_at(grid, {x, y - 1}, limits),
      get_at(grid, {x + 1, y}, limits),
      get_at(grid, {x, y + 1}, limits)
    }
  end

  # Treat OOB like a wall
  defp get_at(_grid, {x, y}, {w, h}) when x < 0 or y < 0 or x >= w or y >= h, do: "#"
  defp get_at(grid, pos, _limits), do: Map.get(grid, pos, ".")

  def runtime(char) do
    case char do
      "|" -> 2
      "-" -> 3
      "F" -> 5
      "7" -> 7
      "L" -> 11
      "J" -> 13
      _ -> 0
    end
  end

  def get_data(lines) do
    for {line, y} <- lines |> Enum.with_index(),
        {char, x} <-
          line
          |> String.graphemes()
          |> Enum.with_index(),
        reduce: {%{}, [], {0, 0}} do
      {grid, unknown, {w, h}} ->
        {grid, unknown} =
          if char == ".",
            do: {grid, [{x, y} | unknown]},
            else: {Map.put(grid, {x, y}, char), unknown}

        {grid, unknown, {max(w, x + 1), max(h, y + 1)}}
    end
  end

  # Resolve grid until there's an inconsistency or nothing changes on a single pass
  def resolve(grid, limits, total, unknown) do
    result =
      Enum.reduce_while(unknown, {grid, []}, fn pos, {grid, rest} ->
        nbs = neighbours(grid, pos, limits)

        case infer(nbs) do
          "." ->
            {:cont, {grid, [pos | rest]}}

          pipe ->
            case place(grid, pos, pipe, nbs, total) do
              {:ok, grid} -> {:cont, {grid, rest}}
              :error -> {:halt, :error}
            end
        end
      end)

    case result do
      :error -> :error
      {grid, rest} when length(rest) == length(unknown) -> {:ok, grid, rest}
      {grid, rest} -> resolve(grid, limits, total, rest)
    end
  end

  def find_full_grid(grid, limits, total, unknown) do
    case resolve(grid, limits, total, unknown) do
      :error ->
        :error

      {:ok, grid, []} ->
        {:ok, grid}

      {:ok, grid, [pos | rest]} ->
        nbs = neighbours(grid, pos, limits)

        Enum.find_value(@pipes, :error, fn pipe ->
          with {:ok, grid} <- place(grid, pos, pipe, nbs, total),
               {:ok, grid} <- find_full_grid(grid, limits, total, rest) do
            {:ok, grid}
          else
            :error -> nil
          end
        end)
    end
  end

  defp consistent?(pipe, {w, n, e, s}) do
    Enum.all?([{:w, w, :e}, {:n, n, :s}, {:e, e, :w}, {:s, s, :n}], fn {dir, nb, back} ->
      nb in ["."] or dir in @opens[pipe] == back in @opens[nb]
    end)
  end

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    {grid, unknown, {w, h}} =
      string
      |> String.trim()
      |> String.split("\n")
      |> get_data()

    total = w * h - Enum.count(grid, fn {_, t} -> t == "#" end)

    {:ok, grid, still_unknown} = resolve(grid, {w, h}, total, unknown)

    p1 = grid |> get_print_time()

    {:ok, grid} = find_full_grid(grid, {w, h}, total, still_unknown)

    p2 = grid |> get_print_time()

    %{p1: p1, p2: p2}
  end

  def out() do
    ex_res =
      @example
      |> solve()

    IO.puts("Example:")
    IO.puts("#{ex_res.p1}, #{ex_res.p2}")

    real_res =
      File.read!("data/#{@day}.txt")
      |> solve()

    IO.puts("Real input:")
    IO.puts("#{real_res.p1}, #{real_res.p2}")
  end
end

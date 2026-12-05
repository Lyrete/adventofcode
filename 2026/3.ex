defmodule Solver do
  @day 3
  @example """
  #..#..#
  .......
  .......
  #..#..#
  .......
  .......
  #..#..#
  """

  # 5 squares, all # with equal length sides

  def find_for_each(points) do
    points
    |> Enum.with_index()
    |> Enum.map(fn {p, i} ->
      tail = Enum.drop(points, i + 1)

      case scan_tail(p, tail) do
        [] -> :abandon
        squares -> {:ok, squares}
      end
    end)
  end

  # State: %{seen: MapSet, active: [candidate], found: [square]}
  # candidate: %{a:, b:, c:, limit_y:}
  # candidate: %{a:, b:, c:, limit_y: py + abs(dx) + abs(dy)}
  defp scan_tail({px, py} = p, tail) do
    state = %{seen: MapSet.new(), active: [], found: []}

    %{found: found} =
      Enum.reduce(tail, state, fn {qx, qy} = q, st ->
        # 1) Prune candidates whose max row has been passed.
        active = Enum.reject(st.active, &(&1.limit_y < qy))

        # 2) Complete candidates when q is one of their corners.
        #    q is not in st.seen yet, so check the *other* corner.
        {active, found} =
          Enum.reduce(active, {[], st.found}, fn cand, {acc, found} ->
            other =
              cond do
                q == cand.b -> cand.c
                q == cand.c -> cand.b
                true -> nil
              end

            cond do
              is_nil(other) ->
                {[cand | acc], found}

              MapSet.member?(st.seen, other) ->
                {acc, [{cand.a, cand.b, cand.c} | found]}

              still_possible?(other, st.seen, qy, qx, cand.limit_y) ->
                {[cand | acc], found}

              true ->
                {acc, found}
            end
          end)

        # 3) Treat q as adjacent candidate a; create two rotations.
        {dx, dy} = {qx - px, qy - py}
        limit_y = py + abs(dx) + abs(dy)

        {active, found} =
          [{-dy, dx}, {dy, -dx}]
          |> Enum.reduce({active, found}, fn {vx, vy}, {acc, found} ->
            b = {px + vx, py + vy}
            c = {qx + vx, qy + vy}
            cand = %{a: q, b: b, c: c, limit_y: limit_y}

            cond do
              # Both corners already seen before q.
              MapSet.member?(st.seen, b) and MapSet.member?(st.seen, c) ->
                {acc, [{q, b, c} | found]}

              # Both corners still possible (seen or future within limit).
              still_possible?(b, st.seen, qy, qx, limit_y) and
                  still_possible?(c, st.seen, qy, qx, limit_y) ->
                {[cand | acc], found}

              true ->
                {acc, found}
            end
          end)

        %{st | seen: MapSet.put(st.seen, q), active: active, found: found}
      end)

    found
    |> Enum.uniq_by(fn {a, b, c} -> Enum.sort([p, a, b, c]) end)
    |> Enum.reverse()
  end

  # corner is {x, y}; q is {qx, qy}; list is sorted by (y, x)
  defp still_possible?({cx, cy} = corner, seen, qy, qx, limit_y) do
    cond do
      MapSet.member?(seen, corner) -> true
      # past this candidate's tight row bound
      cy > limit_y -> false
      # already passed in (y,x) scan
      cy < qy -> false
      cy == qy and cx <= qx -> false
      true -> true
    end
  end

  def get_coords(input) do
    input
    |> String.split("\n")
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} ->
      line
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.filter(fn {char, _i} -> char == "#" end)
      |> Enum.map(fn {_c, x} -> {x, y} end)
    end)
    |> IO.inspect()
  end

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    p1 =
      string
      |> String.trim()
      |> Solver.get_coords()
      |> Solver.find_for_each()
      |> Enum.map(fn
        {:ok, squares} -> length(squares)
        _ -> 0
      end)
      |> Enum.sum()
      |> IO.inspect()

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

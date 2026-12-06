defmodule Day6 do
  @day 6
  @example """
  7-8
  6-9,8
  1-4,6
  5-7,6,2
  9-2,4
  3-1
  8-3
  """

  def grid(graph) do
    corners = for {k, v} <- graph, MapSet.size(v) == 2, do: k
    [a | others] = corners
    da = GraphUtils.bfs(graph, a)
    # b and d are a's two edge neighbours
    [b, d, _far] = Enum.sort_by(others, &da[&1])
    db = GraphUtils.bfs(graph, b)
    w = da[b]
    h = da[d]

    local =
      Map.new(graph, fn {k, _} ->
        {k, {div(da[k] - db[k] + w, 2), div(da[k] + db[k] - w, 2)}}
      end)

    center =
      if rem(w, 2) == 0 and rem(h, 2) == 0 do
        Enum.find_value(local, fn {k, c} -> c == {div(w, 2), div(h, 2)} && k end)
      end

    %{local: local, w: w, h: h, center: center}
  end

  def locate(%{local: local}, target, known) do
    [{k0, {x0, y0}} | _] = known

    orientations =
      for sx <- [1, -1], sy <- [1, -1], swap <- [false, true] do
        fn {u, v} ->
          {p, q} = if swap, do: {v, u}, else: {u, v}
          {sx * p, sy * q}
        end
      end

    Enum.find_value(orientations, fn t ->
      {p0, q0} = t.(local[k0])

      place = fn k ->
        {p, q} = t.(local[k])
        {p + x0 - p0, q + y0 - q0}
      end

      if Enum.all?(known, fn {k, c} -> place.(k) == c end), do: place.(target)
    end)
  end

  defp parse(line) do
    {left, "-" <> rest} = Integer.parse(line)
    {left, rest |> String.split(",") |> Enum.map(&String.to_integer/1)}
  end

  def build_graph(lines) do
    Enum.reduce(lines, %{}, fn line, acc ->
      {left, right} = parse(line)

      Enum.reduce(right, acc, fn r, acc ->
        acc
        |> Map.update(left, MapSet.new([r]), &MapSet.put(&1, r))
        |> Map.update(r, MapSet.new([left]), &MapSet.put(&1, left))
      end)
    end)
  end

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    graph =
      string
      |> String.trim()
      |> String.split("\n")
      |> build_graph()
      |> grid()

    p1 = graph.center

    {x, y} =
      if string != @example do
        locate(graph, 2026, [{1, {47, 30}}, {2, {29, 59}}, {3, {56, 35}}])
      else
        locate(graph, 7, [{1, {11, 20}}, {2, {10, 22}}, {3, {12, 20}}])
      end

    %{p1: p1, p2: "#{x},#{y}"}
  end

  def out() do
    ex_res =
      @example
      |> Day6.solve()

    IO.puts("Example:")
    IO.puts("#{ex_res.p1}, #{ex_res.p2}")

    real_res =
      File.read!("data/#{@day}.txt")
      |> Day6.solve()

    IO.puts("Real input:")
    IO.puts("#{real_res.p1}, #{real_res.p2}")
  end
end

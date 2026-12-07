defmodule Day7 do
  @day 7
  @example """
  A is at 10606,13707
  B is +17,-161 from A
  C is -91,+60 from D
  E is at 10379,13888
  G is +0,-0 from H
  SHOVEL is between F and C
  F is at 9960,13817
  D is between E and B
  """

  def get_coord(key, list) do
    {func, instr} = Map.get(list, key)

    case func do
      :coords ->
        instr

      :diff ->
        {from, {dx, dy}} = instr
        {x0, y0} = get_coord(from, list)
        {x0 + dx, y0 + dy}

      :between ->
        {end1, end2} = instr
        {x1, y1} = get_coord(end1, list)
        {x2, y2} = get_coord(end2, list)
        {div(x1 + x2, 2), div(y1 + y2, 2)}
    end
  end

  def parse(lines) do
    lines
    |> Enum.map(fn line ->
      [left, right] = line |> String.split(" is ")

      case right do
        "at " <> coord_string ->
          [x, y] = coord_string |> String.split(",") |> Enum.map(&String.to_integer/1)
          {left, :coords, {x, y}}

        "between " <> limits ->
          [end1, end2] = limits |> String.split(" and ")
          {left, :between, {end1, end2}}

        diff_str ->
          [diff_coord, from] = diff_str |> String.split(" from ")
          [dx, dy] = diff_coord |> String.split(",") |> Enum.map(&String.to_integer/1)
          {left, :diff, {from, {dx, dy}}}
      end
    end)
  end

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    ops = string |> String.trim() |> String.split("\n") |> parse()

    {x1, y1} =
      get_coord("SHOVEL", ops |> Map.new(fn {key, ins, th} -> {key, {ins, th}} end))

    {x2, y2} =
      if string != @example do
        Gaussian.find("X", ops) |> IO.inspect()
      else
        {0, 0}
      end

    %{p1: "#{x1},#{y1}", p2: "#{x2},#{y2}"}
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

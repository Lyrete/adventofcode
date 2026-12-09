defmodule Utils do
  def print_grid([]), do: []
  def print_grid(grid) when grid == %{} or grid == [], do: grid

  def print_grid(coord_symbol_map) do
    grid = Map.new(coord_symbol_map)

    {min_x, max_x} = grid |> Map.keys() |> Enum.map(&elem(&1, 0)) |> Enum.min_max()
    {min_y, max_y} = grid |> Map.keys() |> Enum.map(&elem(&1, 1)) |> Enum.min_max()

    for y <- min_y..max_y do
      for x <- min_x..max_x, into: "" do
        grid |> Map.get({x, y}, ".") |> to_string()
      end
    end
    |> Enum.join("\n")
    |> IO.puts()

    coord_symbol_map
  end
end

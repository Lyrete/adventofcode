defmodule Day10 do
  @day 10
  @example """
  ###################
  #@#...#@....#@....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################

  #########################
  #@..#.#@....#@..#.#@....#
  #.###.#.#####.#.#.#####.#
  #.....#.#...#.#.#.#.#...#
  #####.#.#.###.###.#.#.###
  #....S#....S#....S#....S#
  #########################

  #########################
  #@..#...#@....#.#@......#
  #.#.#.#.#.#####.#.#.#####
  #.#...#.#.#.....#.#.....#
  #.#######.#.###.#.#####.#
  #...#...#.#...#.#.#...#.#
  #.#.#.###.###.#.#.###.#.#
  #.#....S#.....#S#...#..S#
  #########################
  """
  @dirs [{0, -1}, {0, 1}, {-1, 0}, {1, 0}]

  def get_moves({x, y}) do
    [{x + 1, y}, {x, y + 1}, {x - 1, y}, {x, y - 1}]
  end

  def get_dist({x1, y1}, {x2, y2}) do
    abs(x1 - x2) + abs(y1 - y2)
  end

  defp step({x, y}, {dx, dy}, walls) do
    next = {x + dx, y + dy}
    # blocked: stay put
    if MapSet.member?(walls, next), do: {x, y}, else: next
  end

  def h(positions, targets) do
    Enum.zip_reduce(positions, targets, 0, fn start, target, acc ->
      max(acc, get_dist(start, target))
    end)
  end

  defp walk_all_paths(pq, seen, targets, walls) do
    if :gb_sets.is_empty(pq) do
      :not_found
    else
      {{_p, positions, input_length}, pq} = :gb_sets.take_smallest(pq)

      cond do
        positions == targets ->
          {:found, input_length}

        MapSet.member?(seen, positions) ->
          walk_all_paths(pq, seen, targets, walls)

        true ->
          pq =
            Enum.reduce(@dirs, pq, fn dir, pq ->
              moved = Enum.map(positions, &step(&1, dir, walls))

              # Only add something that actually moved a robot
              if moved != positions do
                input_length = input_length + 1

                :gb_sets.add(
                  {input_length + h(moved, targets), moved, input_length},
                  pq
                )
              else
                pq
              end
            end)

          walk_all_paths(pq, MapSet.put(seen, positions), targets, walls)
      end
    end
  end

  defp walk_path(pq, seen, walls, target) do
    if :gb_sets.is_empty(pq) do
      :not_found
    else
      {{_p, pos, path_length}, pq} = :gb_sets.take_smallest(pq)

      cond do
        pos === target ->
          {:found, path_length}

        MapSet.member?(seen, pos) ->
          walk_path(pq, seen, walls, target)

        MapSet.member?(walls, pos) ->
          walk_path(pq, MapSet.put(seen, pos), walls, target)

        true ->
          pq =
            Enum.reduce(
              get_moves(pos),
              pq,
              &:gb_sets.add({get_dist(&1, target), &1, path_length + 1}, &2)
            )

          walk_path(pq, MapSet.put(seen, pos), walls, target)
      end
    end
  end

  def find_path(start, target, walls) do
    pq = :gb_sets.singleton({get_dist(start, target), start, 0})
    {:found, path_length} = walk_path(pq, MapSet.new(), walls, target)
    path_length
  end

  def find_moves_simultaneous(robots, shelters, walls) do
    pq =
      :gb_sets.singleton({h(robots, shelters), robots, 0})

    {:found, length} = walk_all_paths(pq, MapSet.new(), shelters, walls)
    length
  end

  def parse_board(board_str) do
    initial = %{walls: MapSet.new(), robots: [], shelters: []}

    res =
      board_str
      |> String.split("\n")
      |> Enum.with_index()
      |> Enum.reduce(initial, fn {row, y}, acc ->
        row
        |> String.graphemes()
        |> Enum.with_index()
        |> Enum.reduce(acc, fn
          {"#", x}, acc -> Map.update!(acc, :walls, &MapSet.put(&1, {x, y}))
          {"@", x}, acc -> Map.update!(acc, :robots, &[{x, y} | &1])
          {"S", x}, acc -> Map.update!(acc, :shelters, &[{x, y} | &1])
          {".", _x}, acc -> acc
        end)
      end)

    # The output is shaped in a way where there's always a wall on the left
    # of a shelter, so there's only one target for a path
    {res.walls, res.robots, res.shelters}
  end

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    {p1, p2} =
      string
      |> String.trim()
      |> String.split("\n\n")
      |> Enum.reduce({1, 1}, fn board_str, {p1acc, p2acc} ->
        {walls, robots, shelters} = board_str |> parse_board()

        {p1acc *
           (Enum.zip(robots, shelters)
            |> Enum.sum_by(fn {start, target} ->
              find_path(start, target, walls)
            end)), p2acc * find_moves_simultaneous(robots, shelters, walls)}
      end)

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

defmodule Gaussian do
  @eps 1.0e-9

  @doc """
  Solve a single key's coordinates

  ops: instruction set, either raw `{key, func, instr}` tuples or
       map entries `{key, {func, instr}}`, where values are
       `{:coords, {x, y}} | {:diff, {from, {dx, dy}}} | {:between, {a, b}}`

  Returns `{:ok, {x, y}}`, `{:error, {:underdetermined, deps}}` (deps = the free
  keys the target still depends on), `{:error, :inconsistent}` or
  `{:error, :unknown_key}`.
  """
  def find(target, ops) do
    eqs = equations(ops)

    keys =
      eqs
      |> Enum.flat_map(fn {terms, _} -> Enum.map(terms, &elem(&1, 0)) end)
      |> Enum.uniq()

    idx = keys |> Enum.with_index() |> Map.new()

    case idx do
      %{^target => t} ->
        with {:ok, x} <- solve_for(eqs, idx, keys, t, 0),
             {:ok, y} <- solve_for(eqs, idx, keys, t, 1) do
          {:ok, {round(x), round(y)}}
        end

      _ ->
        {:error, :unknown_key}
    end
  end

  @doc """
  Keys referenced by `:diff` / `:between` rules that are never
  defined themselves. Handy for spotting parse issues or missing points.
  """
  def undefined_keys(ops, extra \\ []) do
    entries = Enum.map(ops, &normalize/1)
    defined = MapSet.new(entries, &elem(&1, 0))

    referenced =
      Enum.flat_map(entries, fn
        {_, :coords, _} -> []
        {_, :diff, {from, _}} -> [from]
        {_, :between, {a, b}} -> [a, b]
      end) ++ Enum.flat_map(extra, fn {m, a, b} -> [m, a, b] end)

    referenced |> MapSet.new() |> MapSet.difference(defined) |> MapSet.to_list()
  end

  defp normalize({k, {func, instr}}), do: {k, func, instr}
  defp normalize({_k, _func, _instr} = op), do: op

  # Each rule becomes a linear equation: [{key, coef}] = {rhs_x, rhs_y}
  defp equations(ops, extra \\ []) do
    Enum.map(ops, &(&1 |> normalize() |> equation())) ++
      Enum.map(extra, fn {m, a, b} -> {[{m, 2}, {a, -1}, {b, -1}], {0, 0}} end)
  end

  defp equation({k, :coords, xy}), do: {[{k, 1}], xy}
  defp equation({k, :diff, {from, d}}), do: {[{k, 1}, {from, -1}], d}
  defp equation({k, :between, {a, b}}), do: {[{k, 2}, {a, -1}, {b, -1}], {0, 0}}

  defp solve_for(eqs, idx, keys, t, axis) do
    n = map_size(idx)

    rows =
      for {terms, rhs} <- eqs do
        coeffs =
          Enum.reduce(terms, List.duplicate(0.0, n), fn {k, c}, row ->
            List.update_at(row, Map.fetch!(idx, k), &(&1 + c))
          end)

        coeffs ++ [elem(rhs, axis) * 1.0]
      end

    {rows, pivots} = rref(rows, n)
    {pivot_rows, zero_rows} = Enum.split(rows, length(pivots))
    free = Enum.to_list(0..(n - 1)//1) -- pivots

    cond do
      Enum.any?(zero_rows, &(abs(List.last(&1)) > @eps)) ->
        {:error, :inconsistent}

      t not in pivots ->
        {:error, {:underdetermined, [Enum.at(keys, t)]}}

      true ->
        row = Enum.at(pivot_rows, Enum.find_index(pivots, &(&1 == t)))

        # Pinned only if the target's row doesn't depend on any free unknown
        deps = Enum.filter(free, &(abs(Enum.at(row, &1)) >= @eps))

        if deps == [],
          do: {:ok, List.last(row)},
          else: {:error, {:underdetermined, Enum.map(deps, &Enum.at(keys, &1))}}
    end
  end

  # Gauss-Jordan with partial pivoting; returns {rows, pivot_cols}.
  defp rref(rows, n) do
    Enum.reduce(0..(n - 1)//1, {rows, []}, fn col, {rows, pivots} ->
      {done, rest} = Enum.split(rows, length(pivots))

      best =
        rest
        |> Enum.with_index()
        |> Enum.max_by(fn {row, _} -> abs(Enum.at(row, col)) end, &>=/2, fn -> nil end)

      with {prow, i} <- best,
           pivot when abs(pivot) >= @eps <- Enum.at(prow, col) do
        prow = Enum.map(prow, &(&1 / pivot))

        eliminate = fn row ->
          f = Enum.at(row, col)
          Enum.zip_with(row, prow, fn x, p -> x - f * p end)
        end

        done = Enum.map(done, eliminate)
        rest = rest |> List.delete_at(i) |> Enum.map(eliminate)
        {done ++ [prow | rest], pivots ++ [col]}
      else
        _ -> {rows, pivots}
      end
    end)
  end
end

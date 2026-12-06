defmodule GraphUtils do
  def bfs(graph, start) do
    do_bfs(graph, :queue.from_list([start]), %{start => 0})
  end

  defp do_bfs(graph, queue, dist) do
    case :queue.out(queue) do
      {:empty, _} ->
        dist

      {{:value, node}, queue} ->
        d = dist[node]

        {queue, dist} =
          graph
          |> Map.get(node, MapSet.new())
          |> Enum.reduce({queue, dist}, fn n, {q, ds} ->
            if Map.has_key?(ds, n),
              do: {q, ds},
              else: {:queue.in(n, q), Map.put(ds, n, d + 1)}
          end)

        do_bfs(graph, queue, dist)
    end
  end
end

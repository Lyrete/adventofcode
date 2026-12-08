defmodule Day8 do
  @day 8
  @example """
  Seed: abcde
  Password start: 60
  Password length: 8
  """

  #
  # Step 11:
  # abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccd
  #           ^^^^^^^^^^^                                       vvvvvvvvvvv
  # abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc

  def parse(input) do
    [
      "Seed: " <> seed,
      "Password start: " <> start,
      "Password length: " <> length
    ] =
      input |> String.split("\n")

    {seed, start |> String.to_integer(), length |> String.to_integer()}
  end

  # Go backwards from original index and find where char originated from
  # index starts at 1
  def find_char_idx(i, seed_length) do
    if i <= seed_length do
      i
    else
      # find step index appears on
      # seed_length + n(n+1) / 2 = i
      {:ok, [pos, _neg]} = Quadratic.solve(1, 1, -2 * (i - seed_length))

      # The positive quadratic solution is either a natural number
      # if the index is exactly at the end of what a step wrote
      # or a decimal if it's going to be written during the next step
      step = ceil(pos)

      find_char_idx(2 * step + seed_length + Math.gauss_sum(step - 1) - i, seed_length)
    end
  end

  @spec solve(String.t()) :: %{p1: integer(), p2: integer()}
  def solve(string) do
    {seed, start, length} = string |> String.trim() |> parse()
    seed_length = String.length(seed)

    p1 =
      for i <- start..(start + length - 1), reduce: "" do
        acc -> acc <> String.at(seed, find_char_idx(i, seed_length) - 1)
      end

    start2 = 100_000_000_000_000 + start

    p2 =
      for i <- start2..(start2 + length - 1), reduce: "" do
        acc -> acc <> String.at(seed, find_char_idx(i, seed_length) - 1)
      end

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

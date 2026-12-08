defmodule Quadratic do
  @doc """
  Solves ax^2 + bx + c = 0 for real roots.
  """
  def solve(0, _b, _c), do: {:error, :not_quadratic}

  def solve(a, b, c) do
    discriminant = b * b - 4 * a * c
    solve_with_discriminant(a, b, discriminant)
  end

  # Two distinct real roots
  defp solve_with_discriminant(a, b, d) when d > 0 do
    sqrt_d = :math.sqrt(d)
    x1 = (-b + sqrt_d) / (2 * a)
    x2 = (-b - sqrt_d) / (2 * a)
    {:ok, [x1, x2]}
  end

  # One repeated real root
  defp solve_with_discriminant(a, b, d) when d == 0 do
    x = -b / (2 * a)
    {:ok, [x]}
  end

  # No real roots (complex roots)
  defp solve_with_discriminant(_a, _b, d) when d < 0 do
    {:ok, []}
  end
end

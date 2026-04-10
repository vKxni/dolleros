defmodule Dolleros.Products do
  @moduledoc """
  The Products context.
  """

  import Ecto.Query, warn: false
  alias Dolleros.Repo
  alias Dolleros.Products.Product

  @doc """
  Gets all products for a user.
  """
  def list_user_products(user_id) do
    Repo.all(from p in Product, where: p.user_id == ^user_id, order_by: [desc: p.inserted_at])
  end

  @doc """
  Gets a single product.
  """
  def get_product!(id) do
    Repo.get!(Product, id)
  end

  @doc """
  Creates a product.
  """
  def create_product(attrs \\ %{}) do
    %Product{}
    |> Product.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a product.
  """
  def update_product(%Product{} = product, attrs) do
    product
    |> Product.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a product.
  """
  def delete_product(%Product{} = product) do
    Repo.delete(product)
  end

  @doc """
  Calculates total profit for all products of a user.
  """
  def calculate_total_profit(user_id) do
    from(p in Product, where: p.user_id == ^user_id)
    |> Repo.all()
    |> Enum.reduce(Decimal.new(0), fn product, acc ->
      profit = Product.profit(product)

      if profit do
        Decimal.add(acc, profit)
      else
        acc
      end
    end)
  end

  @doc """
  Calculates total purchase cost for all products of a user.
  """
  def calculate_total_purchase_cost(user_id) do
    from(p in Product, where: p.user_id == ^user_id, select: sum(p.purchase_price))
    |> Repo.one()
    |> case do
      nil -> Decimal.new(0)
      amount -> amount || Decimal.new(0)
    end
  end
end

defmodule Dolleros.Products.Product do
  use Ecto.Schema
  import Ecto.Changeset

  schema "products" do
    field :name, :string
    field :purchase_price, :decimal
    field :selling_price, :decimal
    belongs_to :user, Dolleros.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(product, attrs) do
    product
    |> cast(attrs, [:name, :purchase_price, :selling_price, :user_id])
    |> validate_required([:name, :purchase_price, :selling_price, :user_id])
    |> validate_number(:purchase_price, greater_than: 0)
    |> validate_number(:selling_price, greater_than_or_equal_to: 0)
    |> validate_length(:name, min: 1, max: 255)
  end

  @doc """
  Calculates the profit: selling_price - purchase_price
  """
  def profit(%__MODULE__{} = product) do
    if product.selling_price && product.purchase_price do
      Decimal.sub(product.selling_price, product.purchase_price)
    else
      nil
    end
  end

  @doc """
  Calculates the margin percentage: (profit / purchase_price) * 100
  """
  def margin_percentage(%__MODULE__{} = product) do
    if product.selling_price && product.purchase_price && product.purchase_price > 0 do
      profit = profit(product)
      Decimal.mult(Decimal.div(profit, product.purchase_price), Decimal.new(100))
    else
      nil
    end
  end
end

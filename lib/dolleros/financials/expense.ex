defmodule Dolleros.Financials.Expense do
  use Ecto.Schema
  import Ecto.Changeset

  schema "expenses" do
    field :category, :string
    field :amount, :decimal
    field :description, :string
    field :expense_date, :date
    belongs_to :user, Dolleros.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(expense, attrs) do
    expense
    |> cast(attrs, [:category, :amount, :description, :expense_date, :user_id])
    |> validate_required([:category, :amount, :expense_date, :user_id])
    |> validate_inclusion(:category, ["fixed_cost", "variable_cost", "other"])
    |> validate_number(:amount, greater_than: 0)
  end
end

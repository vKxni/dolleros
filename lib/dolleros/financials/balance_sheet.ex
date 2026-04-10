defmodule Dolleros.Financials.BalanceSheet do
  use Ecto.Schema
  import Ecto.Changeset

  schema "balance_sheets" do
    field :year, :integer
    field :month, :integer
    field :total_profit, :decimal
    field :total_expenses, :decimal
    field :total_cost, :decimal
    belongs_to :user, Dolleros.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(balance_sheet, attrs) do
    balance_sheet
    |> cast(attrs, [:year, :month, :total_profit, :total_expenses, :total_cost, :user_id])
    |> validate_required([:year, :month, :user_id])
    |> validate_number(:year, greater_than: 1900)
    |> validate_inclusion(:month, 1..12)
    |> unique_constraint([:user_id, :year, :month],
      name: :balance_sheets_user_id_year_month_index)
  end
end

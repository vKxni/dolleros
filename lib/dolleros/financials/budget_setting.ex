defmodule Dolleros.Financials.BudgetSetting do
  use Ecto.Schema
  import Ecto.Changeset

  schema "budget_settings" do
    field :monthly_budget, :decimal
    field :currency, :string, default: "EUR"
    belongs_to :user, Dolleros.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(budget_setting, attrs) do
    budget_setting
    |> cast(attrs, [:monthly_budget, :currency, :user_id])
    |> validate_required([:monthly_budget, :currency, :user_id])
    |> validate_number(:monthly_budget, greater_than: 0)
    |> validate_inclusion(:currency, ["EUR", "USD", "GBP"])
  end
end

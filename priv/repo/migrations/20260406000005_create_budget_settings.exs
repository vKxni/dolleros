defmodule Dolleros.Repo.Migrations.CreateBudgetSettings do
  use Ecto.Migration

  def change do
    create table(:budget_settings) do
      add :monthly_budget, :decimal, precision: 12, scale: 2, null: false
      add :currency, :string, default: "EUR", null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:budget_settings, [:user_id])
  end
end

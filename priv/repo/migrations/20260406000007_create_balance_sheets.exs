defmodule Dolleros.Repo.Migrations.CreateBalanceSheets do
  use Ecto.Migration

  def change do
    create table(:balance_sheets) do
      add :year, :integer, null: false
      add :month, :integer, null: false
      add :total_profit, :decimal, precision: 12, scale: 2
      add :total_expenses, :decimal, precision: 12, scale: 2
      add :total_cost, :decimal, precision: 12, scale: 2
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:balance_sheets, [:user_id, :year, :month],
      name: :balance_sheets_user_id_year_month_index
    )
  end
end

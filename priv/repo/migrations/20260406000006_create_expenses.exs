defmodule Dolleros.Repo.Migrations.CreateExpenses do
  use Ecto.Migration

  def change do
    create table(:expenses) do
      add :category, :string, null: false
      add :amount, :decimal, precision: 12, scale: 2, null: false
      add :description, :string
      add :expense_date, :date, null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:expenses, [:user_id])
    create index(:expenses, [:expense_date])
  end
end

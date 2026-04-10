defmodule Dolleros.Repo.Migrations.CreateProducts do
  use Ecto.Migration

  def change do
    create table(:products) do
      add :name, :string, null: false
      add :purchase_price, :decimal, precision: 10, scale: 2, null: false
      add :selling_price, :decimal, precision: 10, scale: 2, null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:products, [:user_id])
  end
end

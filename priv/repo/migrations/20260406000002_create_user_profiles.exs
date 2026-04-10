defmodule Dolleros.Repo.Migrations.CreateUserProfiles do
  use Ecto.Migration

  def change do
    create table(:user_profiles) do
      add :full_name, :string, null: false
      add :email, :string, null: false
      add :business_type, :string
      add :setup_completed, :boolean, default: false, null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:user_profiles, [:email])
    create unique_index(:user_profiles, [:user_id])
  end
end

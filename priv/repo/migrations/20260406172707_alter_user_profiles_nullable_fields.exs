defmodule Dolleros.Repo.Migrations.AlterUserProfilesNullableFields do
  use Ecto.Migration

  def change do
    alter table(:user_profiles) do
      modify :full_name, :string, null: true
      modify :email, :string, null: true
    end

    drop unique_index(:user_profiles, [:email])
  end
end

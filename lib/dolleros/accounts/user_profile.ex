defmodule Dolleros.Accounts.UserProfile do
  use Ecto.Schema
  import Ecto.Changeset

  schema "user_profiles" do
    field :full_name, :string
    field :email, :string
    field :business_type, :string
    field :setup_completed, :boolean, default: false
    belongs_to :user, Dolleros.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(user_profile, attrs) do
    user_profile
    |> cast(attrs, [:full_name, :email, :business_type, :setup_completed])
    |> validate_email_if_present()
    |> unique_constraint(:email, message: "Email already taken")
  end

  defp validate_email_if_present(changeset) do
    case get_field(changeset, :email) do
      nil -> changeset
      "" -> changeset
      _email ->
        changeset
        |> validate_format(:email, ~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/,
          message: "Please provide a valid email address")
    end
  end

  @doc false
  def setup_changeset(user_profile, attrs) do
    user_profile
    |> cast(attrs, [:full_name, :email, :business_type, :setup_completed])
    |> validate_required([:full_name, :email])
    |> validate_format(:email, ~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/,
      message: "Please provide a valid email address")
    |> unique_constraint(:email, message: "Email already taken")
  end
end

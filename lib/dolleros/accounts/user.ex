defmodule Dolleros.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :username, :string
    field :password, :string, virtual: true, redact: true
    field :password_hash, :string, redact: true
    has_one :profile, Dolleros.Accounts.UserProfile, on_replace: :delete
    has_many :sessions, Dolleros.Accounts.Session, on_delete: :delete_all
    has_many :products, Dolleros.Products.Product, on_delete: :delete_all
    has_many :budget_settings, Dolleros.Financials.BudgetSetting, on_delete: :delete_all
    has_many :expenses, Dolleros.Financials.Expense, on_delete: :delete_all
    has_many :balance_sheets, Dolleros.Financials.BalanceSheet, on_delete: :delete_all

    timestamps(type: :utc_datetime)
  end

  @doc """
  A user changeset for registration.
  """
  def registration_changeset(user, attrs) do
    user
    |> cast(attrs, [:username, :password])
    |> validate_required([:username, :password])
    |> validate_username()
    |> validate_password()
    |> unique_constraint(:username, message: "Username already taken")
  end

  defp validate_username(changeset) do
    changeset
    |> validate_required([:username])
    |> validate_length(:username, min: 3, max: 30)
    |> validate_format(:username, ~r/^[a-zA-Z0-9_.-]+$/,
      message: "Username can only contain letters, numbers, underscores, dots and hyphens")
  end

  defp validate_password(changeset) do
    changeset
    |> validate_required([:password])
    |> validate_length(:password, min: 8, max: 72)
    |> prepare_changes(&hash_password/1)
  end

  defp hash_password(changeset) do
    password = get_change(changeset, :password)

    if password do
      put_change(changeset, :password_hash, Pbkdf2.hash_pwd_salt(password))
    else
      changeset
    end
  end

  @doc """
  Verifies the password.
  """
  def valid_password?(%Dolleros.Accounts.User{password_hash: password_hash}, password)
      when is_binary(password_hash) and byte_size(password) > 0 do
    Pbkdf2.verify_pass(password, password_hash)
  end

  def valid_password?(_, _), do: false
end

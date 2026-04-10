defmodule Dolleros.Accounts do
  @moduledoc """
  The Accounts context.
  """

  import Ecto.Query, warn: false
  alias Dolleros.Repo
  alias Dolleros.Accounts.User
  alias Dolleros.Accounts.UserProfile
  alias Dolleros.Accounts.Session

  @doc """
  Gets a user by username and password.
  """
  def authenticate_user(username, password) do
    user = Repo.get_by(User, username: username)

    cond do
      user && User.valid_password?(user, password) ->
        {:ok, user}

      true ->
        {:error, "Invalid username or password"}
    end
  end

  @doc """
  Registers a user.
  """
  def register_user(attrs \\ %{}) do
    %User{}
    |> User.registration_changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Gets a user by id.
  """
  def get_user!(id) do
    Repo.get!(User, id)
  end

  @doc """
  Creates a user profile.
  """
  def create_user_profile(user_id, attrs \\ %{}) do
    %UserProfile{user_id: user_id}
    |> UserProfile.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Gets a user profile by user_id.
  """
  def get_user_profile(user_id) do
    Repo.get_by(UserProfile, user_id: user_id)
  end

  @doc """
  Updates a user profile.
  """
  def update_user_profile(%UserProfile{} = profile, attrs) do
    profile
    |> UserProfile.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Updates a user profile during setup (with validation of required fields).
  """
  def update_user_profile_setup(%UserProfile{} = profile, attrs) do
    profile
    |> UserProfile.setup_changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Creates a session.
  """
  def create_session(user_id) do
    token = Session.generate_token()
    expires_at = Session.expiration_time()

    %Session{}
    |> Session.changeset(%{
      token: token,
      expires_at: expires_at,
      user_id: user_id
    })
    |> Repo.insert()
  end

  @doc """
  Gets a session by token if it's not expired.
  """
  def get_valid_session(token) do
    query =
      from s in Session,
        where: s.token == ^token and s.expires_at > ^DateTime.utc_now(),
        preload: :user

    Repo.one(query)
  end

  @doc """
  Deletes a session.
  """
  def delete_session(token) do
    case Repo.get_by(Session, token: token) do
      nil -> {:error, "Session not found"}
      session -> Repo.delete(session)
    end
  end

  @doc """
  Updates session expiration time to extend the session.
  """
  def extend_session(session_token) do
    case get_valid_session(session_token) do
      nil ->
        {:error, "Session expired"}

      session ->
        session
        |> Session.changeset(%{expires_at: Session.expiration_time()})
        |> Repo.update()
    end
  end

  @doc """
  Cleans up expired sessions.
  """
  def cleanup_expired_sessions do
    from(s in Session, where: s.expires_at <= ^DateTime.utc_now())
    |> Repo.delete_all()
  end
end

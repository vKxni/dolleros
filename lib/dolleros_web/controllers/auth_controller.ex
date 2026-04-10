defmodule DollerosWeb.AuthController do
  use DollerosWeb, :controller

  alias Dolleros.Accounts

  def login(conn, _params) do
    # Always show login page - if they're logged in, they might want to switch accounts
    render(conn, :login, csrf_token: Plug.CSRFProtection.get_csrf_token())
  end

  def signup(conn, _params) do
    # Always show signup page
    render(conn, :signup, csrf_token: Plug.CSRFProtection.get_csrf_token())
  end

  def create(conn, %{"username" => username, "password" => password}) do
    case Accounts.authenticate_user(username, password) do
      {:ok, user} ->
        conn
        |> put_session(:user_id, user.id)
        |> put_flash(:info, "Login successful!")
        |> redirect(to: ~p"/dashboard")

      {:error, message} ->
        conn
        |> put_flash(:error, message)
        |> redirect(to: ~p"/login")
    end
  end

  def register(conn, %{"username" => username, "password" => password, "password_confirmation" => password_confirmation}) do
    cond do
      String.length(username) < 3 ->
        conn
        |> put_flash(:error, "Username must be at least 3 characters")
        |> redirect(to: ~p"/signup")

      String.length(password) < 8 ->
        conn
        |> put_flash(:error, "Password must be at least 8 characters")
        |> redirect(to: ~p"/signup")

      password != password_confirmation ->
        conn
        |> put_flash(:error, "Passwords do not match")
        |> redirect(to: ~p"/signup")

      true ->
        case Accounts.register_user(%{"username" => username, "password" => password}) do
          {:ok, user} ->
            # Create a profile for the user
            case Accounts.create_user_profile(user.id, %{
              "full_name" => "",
              "email" => "",
              "setup_completed" => false
            }) do
              {:ok, _profile} ->
                # Auto-login the user
                conn
                |> put_session(:user_id, user.id)
                |> put_flash(:info, "Account created successfully!")
                |> redirect(to: ~p"/dashboard/setup")

              {:error, _reason} ->
                conn
                |> put_flash(:error, "Error creating profile")
                |> redirect(to: ~p"/signup")
            end

          {:error, _changeset} ->
            conn
            |> put_flash(:error, "Username already taken")
            |> redirect(to: ~p"/signup")
        end
    end
  end

  def logout(conn, _params) do
    conn
    |> delete_session(:user_id)
    |> put_flash(:info, "Logged out successfully")
    |> redirect(to: ~p"/login")
  end
end

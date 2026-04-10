defmodule DollerosWeb.Plugs.AuthPlug do
  @moduledoc """
  Plug for checking user authentication and loading user data.
  """
  import Plug.Conn

  alias Dolleros.Accounts

  def init(opts) do
    opts
  end

  def call(conn, _opts) do
    user_id = get_session(conn, :user_id)

    case user_id && Accounts.get_user!(user_id) do
      %Dolleros.Accounts.User{} = user ->
        conn
        |> assign(:current_user, user)

      _ ->
        conn
        |> assign(:current_user, nil)
    end
  rescue
    Ecto.NoResultsError ->
      conn
      |> assign(:current_user, nil)
  end
end


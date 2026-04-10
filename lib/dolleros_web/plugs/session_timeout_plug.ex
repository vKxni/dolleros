defmodule DollerosWeb.Plugs.SessionTimeoutPlug do
  @moduledoc """
  Plug for handling session timeouts by checking last activity.
  For simple session-based auth, this can be extended later for inactivity tracking.
  """

  def init(opts) do
    opts
  end

  def call(conn, _opts) do
    # This plug can be extended in the future to track last activity time
    # For now, Phoenix's built-in session management handles expiry
    conn
  end
end

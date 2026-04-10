defmodule DollerosWeb.Router do
  use DollerosWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {DollerosWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug DollerosWeb.Plugs.AuthPlug
    plug DollerosWeb.Plugs.SessionTimeoutPlug
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :require_auth do
    plug :check_auth
  end

  defp check_auth(conn, _opts) do
    if conn.assigns[:current_user] do
      conn
    else
      conn |> redirect(to: "/login") |> halt()
    end
  end

  scope "/", DollerosWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  scope "/", DollerosWeb do
    pipe_through [:browser]

    get "/login", AuthController, :login
    get "/signup", AuthController, :signup
    post "/auth/login", AuthController, :create
    post "/auth/register", AuthController, :register
    get "/logout", AuthController, :logout
  end

  scope "/", DollerosWeb do
    pipe_through [:browser, :require_auth]

    live "/dashboard", DashboardLive.Index, :index
    live "/dashboard/setup", DashboardLive.ProfileSetup, :setup
    live "/products", ProductsLive.Index, :index
    live "/expenses", ExpensesLive.Index, :index
    live "/balance-sheet", BalanceSheetLive.Index, :index
  end

  # Other scopes may use custom stacks.
  # scope "/api", DollerosWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:dolleros, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: DollerosWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end

defmodule DollerosWeb.DashboardLive.Index do
  use DollerosWeb, :live_view

  alias Dolleros.{Accounts, Products, Financials}

  def mount(_params, session, socket) do
    # Get user_id from session and load the user
    user = case session["user_id"] do
      user_id when not is_nil(user_id) ->
        Accounts.get_user!(user_id)
      _ ->
        nil
    end

    # Redirect to login if not authenticated
    if is_nil(user) do
      {:ok, redirect(socket, to: ~p"/login")}
    else
      profile = Accounts.get_user_profile(user.id)

      # Create profile if it doesn't exist
      profile = if is_nil(profile) do
        case Accounts.create_user_profile(user.id, %{
          "full_name" => "",
          "email" => "",
          "setup_completed" => false
        }) do
          {:ok, new_profile} -> new_profile
          {:error, _} -> nil
        end
      else
        profile
      end

      # Get financial data
      budget = Financials.get_user_budget(user.id)
      products = Products.list_user_products(user.id)
      total_profit = Products.calculate_total_profit(user.id)

      # Get current month expenses
      today = Date.utc_today()
      month_expenses = Financials.calculate_total_expenses_by_month(user.id, today.year, today.month)
      month_remaining = if budget, do: Decimal.sub(budget.monthly_budget, month_expenses), else: nil

      {:ok,
       socket
       |> assign(:current_user, user)
       |> assign(:profile, profile)
       |> assign(:budget, budget)
       |> assign(:products, products)
       |> assign(:total_profit, total_profit)
       |> assign(:month_expenses, month_expenses)
       |> assign(:month_remaining, month_remaining)
       |> assign(:show_logout_modal, false)}
    end
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-50">
      <!-- Navigation -->
      <nav class="bg-white shadow">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex justify-between items-center h-16">
            <div>
              <h1 class="text-2xl font-bold text-blue-600">Dolleros</h1>
            </div>
            <div class="flex items-center space-x-4">
              <span class="text-gray-700">Welcome, <%= if @profile, do: @profile.full_name || @current_user.username, else: @current_user.username %></span>
              <button
                phx-click="show_logout"
                class="bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded transition"
              >
                Logout
              </button>
            </div>
          </div>
        </div>
      </nav>

      <!-- Main Content -->
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <!-- Profile Setup Alert -->
        <%= if @profile && !@profile.setup_completed do %>
          <div class="mb-6 p-4 bg-yellow-50 border border-yellow-200 rounded-lg">
            <p class="text-yellow-800">
              <strong>Setup Required:</strong> Complete your profile to get started.
              <.link
                navigate={~p"/dashboard/setup"}
                class="text-blue-600 hover:underline font-semibold ml-2"
              >
                Finish setup
              </.link>
            </p>
          </div>
        <% end %>

        <!-- Stats Grid -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
          <!-- Total Profit Card -->
          <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-gray-500 text-sm font-semibold mb-2">Total Profit</h3>
            <p class="text-3xl font-bold text-green-600">
              <%= format_currency(@total_profit) %>
            </p>
          </div>

          <!-- Monthly Budget Card -->
          <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-gray-500 text-sm font-semibold mb-2">Monthly Budget</h3>
            <p class="text-3xl font-bold text-blue-600">
              <%= if @budget, do: format_currency(@budget.monthly_budget), else: "Not set" %>
            </p>
          </div>

          <!-- Remaining Balance Card -->
          <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-gray-500 text-sm font-semibold mb-2">Remaining Balance</h3>
            <p class={["text-3xl font-bold", if(@month_remaining && Decimal.compare(@month_remaining, 0) == :lt, do: "text-red-600", else: "text-green-600")]}>
              <%= if @month_remaining, do: format_currency(@month_remaining), else: "N/A" %>
            </p>
          </div>
        </div>

        <!-- Quick Actions -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
          <!-- Products Card -->
          <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-semibold text-gray-800 mb-4">Products (<%= length(@products) %>)</h3>
            <%= if @products == [] do %>
              <p class="text-gray-600 mb-4">No products yet.</p>
            <% else %>
              <div class="space-y-2 mb-4">
                <%= for product <- Enum.take(@products, 3) do %>
                  <div class="flex justify-between items-center py-2 border-b">
                    <span class="text-gray-800"><%= product.name %></span>
                    <span class="text-green-600 font-semibold">
                      <%= format_currency(Products.Product.profit(product)) %>
                    </span>
                  </div>
                <% end %>
              </div>
            <% end %>
            <.link navigate="/products" class="text-blue-600 hover:underline">
              Manage Products →
            </.link>
          </div>

          <!-- Expenses Card -->
          <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-semibold text-gray-800 mb-4">This Months Spending</h3>
            <p class="text-2xl font-bold text-red-600 mb-4">
              <%= format_currency(@month_expenses) %>
            </p>
            <.link navigate="/expenses" class="text-blue-600 hover:underline">
              Manage Expenses →
            </.link>
          </div>

          <!-- Balance Sheet Card -->
          <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-lg font-semibold text-gray-800 mb-4">Balance Sheet</h3>
            <p class="text-gray-700 mb-4">
              View financial reports and monthly summaries.
            </p>
            <.link navigate="/balance-sheet" class="text-blue-600 hover:underline">
              View Reports →
            </.link>
          </div>
        </div>
      </div>

      <!-- Logout Modal -->
      <%= if @show_logout_modal do %>
        <div class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
          <div class="bg-white rounded-lg shadow-lg p-6 max-w-sm">
            <h2 class="text-xl font-bold text-gray-800 mb-4">Confirm Logout</h2>
            <p class="text-gray-600 mb-6">Are you sure you want to logout?</p>
            <div class="flex justify-end space-x-4">
              <button
                phx-click="hide_logout"
                class="px-4 py-2 text-gray-700 border border-gray-300 rounded hover:bg-gray-50 transition"
              >
                Cancel
              </button>
              <button
                phx-click="logout"
                class="px-4 py-2 bg-red-600 hover:bg-red-700 text-white rounded transition"
              >
                Logout
              </button>
            </div>
          </div>
        </div>
      <% end %>
    </div>
    """
  end

  def handle_event("show_logout", _params, socket) do
    {:noreply, socket |> assign(:show_logout_modal, true)}
  end

  def handle_event("hide_logout", _params, socket) do
    {:noreply, socket |> assign(:show_logout_modal, false)}
  end

  def handle_event("logout", _params, socket) do
    {:noreply,
     socket
     |> redirect(to: ~p"/logout")}
  end

  defp format_currency(nil), do: "€0.00"
  defp format_currency(amount) when is_binary(amount), do: format_currency(Decimal.new(amount))

  defp format_currency(amount) do
    case Decimal.round(amount, 2) do
      dec -> "€#{Decimal.to_string(dec)}"
    end
  end
end

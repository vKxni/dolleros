defmodule DollerosWeb.BalanceSheetLive.Index do
  use DollerosWeb, :live_view

  alias Dolleros.Financials

  def mount(_params, session, socket) do
    # Get user_id from session and load the user
    alias Dolleros.Accounts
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
      today = Date.utc_today()

      sheets = Financials.list_user_balance_sheets(user.id)
      current_sheet = Financials.generate_balance_sheet(user.id, today.year, today.month)

      {:ok,
       socket
       |> assign(:current_user, user)
       |> assign(:balance_sheets, sheets)
       |> assign(:current_year, today.year)
       |> assign(:current_month, today.month)
       |> assign(:current_sheet, current_sheet)}
    end
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-50">
      <nav class="bg-white shadow">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex justify-between items-center h-16">
            <div>
              <h1 class="text-2xl font-bold text-blue-600">Dolleros</h1>
            </div>
            <.link navigate={~p"/dashboard"} class="text-blue-600 hover:underline">
              Back to Dashboard
            </.link>
          </div>
        </div>
      </nav>

      <div class="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <h2 class="text-3xl font-bold text-gray-800 mb-8">Financial Reports</h2>

        <!-- Current Month Report -->
        <%= if elem(@current_sheet, 0) == :ok do %>
          <% {_, sheet} = @current_sheet %>
          <div class="bg-white rounded-lg shadow p-8 mb-8">
            <h3 class="text-2xl font-bold text-gray-800 mb-6">
              <%= format_month(sheet.month, sheet.year) %> Report
            </h3>

            <div class="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
              <!-- Total Cost Card -->
              <div class="bg-gradient-to-br from-orange-50 to-orange-100 rounded-lg p-6 border border-orange-200">
                <h4 class="text-gray-700 text-sm font-semibold mb-2">Total Cost</h4>
                <p class="text-2xl font-bold text-orange-600">
                  <%= format_currency(sheet.total_cost) %>
                </p>
              </div>

              <!-- Total Expenses Card -->
              <div class="bg-gradient-to-br from-red-50 to-red-100 rounded-lg p-6 border border-red-200">
                <h4 class="text-gray-700 text-sm font-semibold mb-2">Total Expenses</h4>
                <p class="text-2xl font-bold text-red-600">
                  <%= format_currency(sheet.total_expenses) %>
                </p>
              </div>

              <!-- Total Profit Card -->
              <div class="bg-gradient-to-br from-green-50 to-green-100 rounded-lg p-6 border border-green-200">
                <h4 class="text-gray-700 text-sm font-semibold mb-2">Total Profit</h4>
                <p class="text-2xl font-bold text-green-600">
                  <%= format_currency(sheet.total_profit) %>
                </p>
              </div>

              <!-- Net Balance Card -->
              <div class="bg-gradient-to-br from-blue-50 to-blue-100 rounded-lg p-6 border border-blue-200">
                <h4 class="text-gray-700 text-sm font-semibold mb-2">Net Balance</h4>
                <p class="text-2xl font-bold text-blue-600">
                  <%= calculate_net_balance(sheet) |> format_currency() %>
                </p>
              </div>
            </div>

            <!-- Details -->
            <div class="bg-gray-50 rounded-lg p-6 mb-6">
              <h4 class="text-lg font-semibold text-gray-800 mb-4">Calculation Details</h4>
              <div class="space-y-3 text-sm">
                <div class="flex justify-between">
                  <span>Product Profit:</span>
                  <span class="font-semibold">+ <%= format_currency(sheet.total_profit) %></span>
                </div>
                <div class="flex justify-between">
                  <span>Total Expenses:</span>
                  <span class="font-semibold">- <%= format_currency(sheet.total_expenses) %></span>
                </div>
                <div class="border-t border-gray-300 pt-3 flex justify-between">
                  <span class="font-semibold">Net Balance:</span>
                  <span class="font-bold text-lg">
                    <%= calculate_net_balance(sheet) |> format_currency() %>
                  </span>
                </div>
              </div>
            </div>

            <div class="flex justify-end">
              <button
                phx-click="export"
                class="px-6 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded transition"
              >
                Export to PDF
              </button>
            </div>
          </div>
        <% end %>

        <!-- Previous Reports -->
        <div class="mt-12">
          <h3 class="text-2xl font-bold text-gray-800 mb-6">Previous Reports</h3>

          <%= if @balance_sheets == [] do %>
            <div class="bg-white rounded-lg shadow p-6 text-center">
              <p class="text-gray-600">No previous reports available.</p>
            </div>
          <% else %>
            <div class="bg-white rounded-lg shadow overflow-hidden">
              <table class="w-full">
                <thead class="bg-gray-100 border-b border-gray-200">
                  <tr>
                    <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Period</th>
                    <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Profit</th>
                    <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Expenses</th>
                    <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Net Balance</th>
                    <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  <%= for sheet <- @balance_sheets do %>
                    <tr class="border-b border-gray-200 hover:bg-gray-50">
                      <td class="px-6 py-4 text-gray-800 font-semibold">
                        <%= format_month(sheet.month, sheet.year) %>
                      </td>
                      <td class="px-6 py-4 text-green-600 font-semibold">
                        <%= format_currency(sheet.total_profit) %>
                      </td>
                      <td class="px-6 py-4 text-red-600 font-semibold">
                        <%= format_currency(sheet.total_expenses) %>
                      </td>
                      <td class="px-6 py-4 text-blue-600 font-bold">
                        <%= calculate_net_balance(sheet) |> format_currency() %>
                      </td>
                      <td class="px-6 py-4">
                        <button
                          phx-click="view"
                          phx-value-id={sheet.id}
                          class="text-blue-600 hover:underline text-sm"
                        >
                          View
                        </button>
                      </td>
                    </tr>
                  <% end %>
                </tbody>
              </table>
            </div>
          <% end %>
        </div>
      </div>
    </div>
    """
  end

  def handle_event("export", _params, socket) do
    {:noreply, socket}
  end

  def handle_event("view", %{"id" => _id}, socket) do
    {:noreply, socket}
  end

  defp calculate_net_balance(sheet) do
    profit = sheet.total_profit || Decimal.new(0)
    expenses = sheet.total_expenses || Decimal.new(0)
    Decimal.sub(profit, expenses)
  end

  defp format_currency(amount) when is_nil(amount), do: "EUR0.00"

  defp format_currency(amount) when is_binary(amount) do
    format_currency(Decimal.new(amount))
  end

  defp format_currency(amount) do
    "EUR#{Decimal.to_string(Decimal.round(amount, 2))}"
  end

  defp format_month(month, year) do
    month_name = Calendar.strftime(Date.new!(year, month, 1), "%B")
    "#{month_name} #{year}"
  end
end

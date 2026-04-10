defmodule DollerosWeb.ExpensesLive.Index do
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
      expenses = Financials.list_user_expenses_by_month(user.id, today.year, today.month)
      budget = Financials.get_user_budget(user.id)
      total_expenses = Financials.calculate_total_expenses_by_month(user.id, today.year, today.month)
      expenses_by_category = Financials.calculate_expenses_by_category(user.id, today.year, today.month)

      {:ok,
       socket
       |> assign(:current_user, user)
       |> assign(:expenses, expenses)
       |> assign(:budget, budget)
       |> assign(:total_expenses, total_expenses)
       |> assign(:expenses_by_category, expenses_by_category)
       |> assign(:current_year, today.year)
       |> assign(:current_month, today.month)
       |> assign(:show_form, false)
       |> assign(:form_category, "variable_cost")
       |> assign(:form_amount, "")
       |> assign(:form_description, "")
       |> assign(:form_date, Date.to_string(today))
       |> assign(:errors, [])
       |> assign(:success, false)}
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
        <div class="flex justify-between items-center mb-6">
          <h2 class="text-3xl font-bold text-gray-800">
            Expenses - <%= format_month(@current_month, @current_year) %>
          </h2>
          <button
            phx-click="toggle_form"
            class="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded transition"
          >
            <%= if @show_form, do: "Cancel", else: "Add Expense" %>
          </button>
        </div>

        <%= if @success do %>
          <div class="mb-6 p-4 bg-green-50 border border-green-200 rounded-lg text-green-700">
            Expense added successfully!
          </div>
        <% end %>

        <%= if @errors != [] do %>
          <div class="mb-6 p-4 bg-red-50 border border-red-200 rounded-lg text-red-700">
            <%= for error <- @errors do %>
              <p><%= error %></p>
            <% end %>
          </div>
        <% end %>

        <!-- Budget Summary -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
          <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-gray-500 text-sm font-semibold mb-2">Monthly Budget</h3>
            <p class="text-3xl font-bold text-blue-600">
              <%= if @budget, do: format_currency(@budget.monthly_budget), else: "Not set" %>
            </p>
          </div>

          <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-gray-500 text-sm font-semibold mb-2">Total Spent</h3>
            <p class="text-3xl font-bold text-red-600">
              <%= format_currency(@total_expenses) %>
            </p>
          </div>

          <div class="bg-white rounded-lg shadow p-6">
            <h3 class="text-gray-500 text-sm font-semibold mb-2">Remaining</h3>
            <p class={["text-3xl font-bold", if(@budget && Decimal.compare(Decimal.sub(@budget.monthly_budget, @total_expenses), 0) == :lt, do: "text-red-600", else: "text-green-600")]}>
              <%= if @budget, do: format_currency(Decimal.sub(@budget.monthly_budget, @total_expenses)), else: "N/A" %>
            </p>
          </div>
        </div>

        <!-- Add Expense Form -->
        <%= if @show_form do %>
          <div class="bg-white rounded-lg shadow p-6 mb-8">
            <h3 class="text-xl font-semibold text-gray-800 mb-4">Add New Expense</h3>

            <form phx-submit="save_expense" class="space-y-4">
              <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label for="category" class="block text-gray-700 font-semibold mb-2">Category *</label>
                  <select
                    id="category"
                    name="category"
                    value={@form_category}
                    phx-change="category_change"
                    class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                  >
                    <option value="fixed_cost">Fixed Cost</option>
                    <option value="variable_cost">Variable Cost</option>
                    <option value="other">Other</option>
                  </select>
                </div>

                <div>
                  <label for="amount" class="block text-gray-700 font-semibold mb-2">Amount (EUR) *</label>
                  <input
                    type="number"
                    id="amount"
                    name="amount"
                    value={@form_amount}
                    phx-change="amount_change"
                    step="0.01"
                    min="0.01"
                    class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                    required
                  />
                </div>

                <div>
                  <label for="date" class="block text-gray-700 font-semibold mb-2">Date *</label>
                  <input
                    type="date"
                    id="date"
                    name="date"
                    value={@form_date}
                    phx-change="date_change"
                    class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                    required
                  />
                </div>

                <div>
                  <label for="description" class="block text-gray-700 font-semibold mb-2">Description</label>
                  <input
                    type="text"
                    id="description"
                    name="description"
                    value={@form_description}
                    phx-change="description_change"
                    placeholder="Optional description"
                    class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                  />
                </div>
              </div>

              <div class="flex justify-end space-x-4 mt-6">
                <button
                  type="button"
                  phx-click="toggle_form"
                  class="px-4 py-2 text-gray-700 border border-gray-300 rounded hover:bg-gray-50 transition"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  class="px-4 py-2 bg-green-600 hover:bg-green-700 text-white rounded transition"
                >
                  Add Expense
                </button>
              </div>
            </form>
          </div>
        <% end %>

        <!-- Expenses by Category -->
        <div class="bg-white rounded-lg shadow p-6 mb-8">
          <h3 class="text-lg font-semibold text-gray-800 mb-4">Expenses by Category</h3>
          <%= if map_size(@expenses_by_category) == 0 do %>
            <p class="text-gray-600">No expenses recorded yet.</p>
          <% else %>
            <div class="space-y-3">
              <%= for {category, total} <- @expenses_by_category do %>
                <div class="flex justify-between items-center p-3 bg-gray-50 rounded">
                  <span class="font-semibold text-gray-700">
                    <%= format_category(category) %>
                  </span>
                  <span class="font-semibold text-red-600">
                    <%= format_currency(total) %>
                  </span>
                </div>
              <% end %>
            </div>
          <% end %>
        </div>

        <!-- Expenses Table -->
        <%= if @expenses == [] do %>
          <div class="bg-white rounded-lg shadow p-6 text-center">
            <p class="text-gray-600 text-lg">No expenses for this month.</p>
          </div>
        <% else %>
          <div class="bg-white rounded-lg shadow overflow-hidden">
            <table class="w-full">
              <thead class="bg-gray-100 border-b border-gray-200">
                <tr>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Date</th>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Category</th>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Description</th>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Amount</th>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Actions</th>
                </tr>
              </thead>
              <tbody>
                <%= for expense <- @expenses do %>
                  <tr class="border-b border-gray-200 hover:bg-gray-50">
                    <td class="px-6 py-4 text-gray-800"><%= format_date(expense.expense_date) %></td>
                    <td class="px-6 py-4 text-gray-800"><%= format_category(expense.category) %></td>
                    <td class="px-6 py-4 text-gray-800"><%= expense.description || "N/A" %></td>
                    <td class="px-6 py-4 font-semibold text-red-600"><%= format_currency(expense.amount) %></td>
                    <td class="px-6 py-4 space-x-2">
                      <button
                        phx-click="delete"
                        phx-value-id={expense.id}
                        class="text-red-600 hover:underline text-sm"
                        data-confirm="Are you sure?"
                      >
                        Delete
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
    """
  end

  def handle_event("toggle_form", _params, socket) do
    {:noreply, socket |> assign(:show_form, !socket.assigns.show_form)}
  end

  def handle_event("category_change", %{"category" => category}, socket) do
    {:noreply, socket |> assign(:form_category, category)}
  end

  def handle_event("amount_change", %{"amount" => amount}, socket) do
    {:noreply, socket |> assign(:form_amount, amount)}
  end

  def handle_event("description_change", %{"description" => description}, socket) do
    {:noreply, socket |> assign(:form_description, description)}
  end

  def handle_event("date_change", %{"date" => date}, socket) do
    {:noreply, socket |> assign(:form_date, date)}
  end

  def handle_event("save_expense", _params, socket) do
    user = socket.assigns.current_user

    attrs = %{
      "user_id" => user.id,
      "category" => socket.assigns.form_category,
      "amount" => parse_decimal(socket.assigns.form_amount),
      "description" => socket.assigns.form_description,
      "expense_date" => socket.assigns.form_date
    }

    case Financials.create_expense(attrs) do
      {:ok, _expense} ->
        today = Date.utc_today()
        expenses = Financials.list_user_expenses_by_month(user.id, today.year, today.month)
        total_expenses = Financials.calculate_total_expenses_by_month(user.id, today.year, today.month)
        expenses_by_category = Financials.calculate_expenses_by_category(user.id, today.year, today.month)

        {:noreply,
         socket
         |> assign(:expenses, expenses)
         |> assign(:total_expenses, total_expenses)
         |> assign(:expenses_by_category, expenses_by_category)
         |> assign(:show_form, false)
         |> assign(:form_amount, "")
         |> assign(:form_description, "")
         |> assign(:success, true)}

      {:error, changeset} ->
        errors = format_changeset_errors(changeset)
        {:noreply, socket |> assign(:errors, errors)}
    end
  end

  def handle_event("delete", %{"id" => id}, socket) do
    user = socket.assigns.current_user
    expense = Financials.Expense |> Dolleros.Repo.get!(id)

    case Financials.delete_expense(expense) do
      {:ok, _} ->
        today = Date.utc_today()
        expenses = Financials.list_user_expenses_by_month(user.id, today.year, today.month)
        total_expenses = Financials.calculate_total_expenses_by_month(user.id, today.year, today.month)
        expenses_by_category = Financials.calculate_expenses_by_category(user.id, today.year, today.month)

        {:noreply,
         socket
         |> assign(:expenses, expenses)
         |> assign(:total_expenses, total_expenses)
         |> assign(:expenses_by_category, expenses_by_category)}

      {:error, _} ->
        {:noreply, socket |> assign(:errors, ["Failed to delete expense"])}
    end
  end

  defp format_currency(amount) when is_nil(amount), do: "EUR0.00"

  defp format_currency(amount) when is_binary(amount) do
    format_currency(Decimal.new(amount))
  end

  defp format_currency(amount) do
    "EUR#{Decimal.to_string(Decimal.round(amount, 2))}"
  end

  defp format_category("fixed_cost"), do: "Fixed Cost"
  defp format_category("variable_cost"), do: "Variable Cost"
  defp format_category("other"), do: "Other"
  defp format_category(cat), do: cat

  defp format_date(date) do
    Calendar.strftime(date, "%d/%m/%Y")
  end

  defp format_month(month, year) do
    month_name = Calendar.strftime(Date.new!(year, month, 1), "%B")
    "#{month_name} #{year}"
  end

  defp parse_decimal(value) when is_binary(value) do
    case Decimal.parse(value) do
      {decimal, ""} -> decimal
      _ -> Decimal.new(0)
    end
  end

  defp parse_decimal(value), do: value

  defp format_changeset_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
    |> Enum.map(fn {_field, errors} -> Enum.join(errors, ", ") end)
  end
end

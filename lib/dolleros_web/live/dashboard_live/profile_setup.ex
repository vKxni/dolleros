defmodule DollerosWeb.DashboardLive.ProfileSetup do
  use DollerosWeb, :live_view

  alias Dolleros.Accounts
  alias Dolleros.Financials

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

      budget = Financials.get_user_budget(user.id)

      {:ok,
       socket
       |> assign(:current_user, user)
       |> assign(:profile, profile)
       |> assign(:budget, budget)
       |> assign(:full_name, (profile && profile.full_name) || "")
       |> assign(:email, (profile && profile.email) || "")
       |> assign(:business_type, (profile && profile.business_type) || "")
       |> assign(:monthly_budget, if(budget, do: Decimal.to_string(budget.monthly_budget), else: ""))
       |> assign(:errors, [])
       |> assign(:success, false)}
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
            <.link navigate={~p"/dashboard"} class="text-blue-600 hover:underline">
              Back to Dashboard
            </.link>
          </div>
        </div>
      </nav>

      <!-- Main Content -->
      <div class="max-w-2xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <div class="bg-white rounded-lg shadow p-8">
          <h2 class="text-2xl font-bold text-gray-800 mb-6">Complete Your Profile</h2>

          <%= if @success do %>
            <div class="mb-6 p-4 bg-green-50 border border-green-200 rounded-lg text-green-700">
              Profile updated successfully!
            </div>
          <% end %>

          <%= if @errors != [] do %>
            <div class="mb-6 p-4 bg-red-50 border border-red-200 rounded-lg text-red-700">
              <%= for error <- @errors do %>
                <p><%= error %></p>
              <% end %>
            </div>
          <% end %>

          <form phx-submit="save_profile" class="space-y-6">
            <!-- Full Name -->
            <div>
              <label for="full_name" class="block text-gray-700 font-semibold mb-2">
                Full Name *
              </label>
              <input
                type="text"
                id="full_name"
                name="full_name"
                value={@full_name}
                phx-change="full_name_change"
                class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                required
              />
            </div>

            <!-- Email -->
            <div>
              <label for="email" class="block text-gray-700 font-semibold mb-2">
                Email Address *
              </label>
              <input
                type="email"
                id="email"
                name="email"
                value={@email}
                phx-change="email_change"
                class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                required
              />
            </div>

            <!-- Business Type -->
            <div>
              <label for="business_type" class="block text-gray-700 font-semibold mb-2">
                Business Type (Optional)
              </label>
              <input
                type="text"
                id="business_type"
                name="business_type"
                value={@business_type}
                phx-change="business_type_change"
                placeholder="e.g., Retail, E-commerce, Service"
                class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>

            <!-- Monthly Budget -->
            <div>
              <label for="monthly_budget" class="block text-gray-700 font-semibold mb-2">
                Monthly Budget (€) *
              </label>
              <input
                type="number"
                id="monthly_budget"
                name="monthly_budget"
                value={@monthly_budget}
                phx-change="monthly_budget_change"
                step="0.01"
                min="0"
                class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                required
              />
              <p class="text-gray-500 text-sm mt-1">Your monthly spending limit</p>
            </div>

            <!-- Submit Button -->
            <div class="flex justify-end space-x-4">
              <.link navigate={~p"/dashboard"} class="px-4 py-2 text-gray-700 border border-gray-300 rounded hover:bg-gray-50 transition">
                Skip
              </.link>
              <button
                type="submit"
                class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded transition"
              >
                Save Profile
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
    """
  end

  def handle_event("full_name_change", %{"full_name" => full_name}, socket) do
    {:noreply, socket |> assign(:full_name, full_name)}
  end

  def handle_event("email_change", %{"email" => email}, socket) do
    {:noreply, socket |> assign(:email, email)}
  end

  def handle_event("business_type_change", %{"business_type" => business_type}, socket) do
    {:noreply, socket |> assign(:business_type, business_type)}
  end

  def handle_event("monthly_budget_change", %{"monthly_budget" => monthly_budget}, socket) do
    {:noreply, socket |> assign(:monthly_budget, monthly_budget)}
  end

  def handle_event("save_profile", _params, socket) do
    user = socket.assigns.current_user
    profile = socket.assigns.profile

    profile_attrs = %{
      "full_name" => socket.assigns.full_name,
      "email" => socket.assigns.email,
      "business_type" => socket.assigns.business_type,
      "setup_completed" => true
    }

    case Accounts.update_user_profile_setup(profile, profile_attrs) do
      {:ok, updated_profile} ->
        # Also save the budget
        budget_attrs = %{
          "monthly_budget" => parse_decimal(socket.assigns.monthly_budget),
          "currency" => "EUR"
        }

        case Financials.set_monthly_budget(user.id, budget_attrs) do
          {:ok, _budget} ->
            {:noreply,
             socket
             |> assign(:profile, updated_profile)
             |> assign(:errors, [])
             |> assign(:success, true)
             |> redirect(to: "/dashboard")}

          {:error, changeset} ->
            errors = format_changeset_errors(changeset)
            {:noreply, socket |> assign(:errors, errors)}
        end

      {:error, changeset} ->
        errors = format_changeset_errors(changeset)
        {:noreply, socket |> assign(:errors, errors)}
    end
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

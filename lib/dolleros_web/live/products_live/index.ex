defmodule DollerosWeb.ProductsLive.Index do
  use DollerosWeb, :live_view

  alias Dolleros.Products
  alias Dolleros.Products.Product

  def mount(_params, session, socket) do
    alias Dolleros.Accounts
    user = case session["user_id"] do
      user_id when not is_nil(user_id) ->
        Accounts.get_user!(user_id)
      _ ->
        nil
    end

    if is_nil(user) do
      {:ok, redirect(socket, to: ~p"/login")}
    else
      products = Products.list_user_products(user.id)

      {:ok,
       socket
       |> assign(:current_user, user)
       |> assign(:products, products)
       |> assign(:show_form, false)
       |> assign(:editing_id, nil)
       |> assign(:form_name, "")
       |> assign(:form_purchase_price, "")
       |> assign(:form_selling_price, "")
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
      <div class="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <div class="flex justify-between items-center mb-6">
          <h2 class="text-3xl font-bold text-gray-800">Products &amp; Pricing</h2>
          <button
            phx-click="toggle_form"
            class="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded transition"
          >
            <%= if @show_form, do: "Cancel", else: "Add Product" %>
          </button>
        </div>

        <%= if @success do %>
          <div class="mb-6 p-4 bg-green-50 border border-green-200 rounded-lg text-green-700">
            Product saved successfully!
          </div>
        <% end %>

        <%= if @errors != [] do %>
          <div class="mb-6 p-4 bg-red-50 border border-red-200 rounded-lg text-red-700">
            <%= for error <- @errors do %>
              <p><%= error %></p>
            <% end %>
          </div>
        <% end %>

        <!-- Form -->
        <%= if @show_form do %>
          <div class="bg-white rounded-lg shadow p-6 mb-8">
            <h3 class="text-xl font-semibold text-gray-800 mb-4">
              <%= if @editing_id, do: "Edit Product", else: "Add New Product" %>
            </h3>

            <form phx-submit="save_product" class="space-y-4">
              <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label for="name" class="block text-gray-700 font-semibold mb-2">Product Name *</label>
                  <input
                    type="text"
                    id="name"
                    name="name"
                    value={@form_name}
                    phx-change="name_change"
                    class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                    required
                  />
                </div>

                <div>
                  <label for="purchase_price" class="block text-gray-700 font-semibold mb-2">
                    Purchase Price (EUR) *
                  </label>
                  <input
                    type="number"
                    id="purchase_price"
                    name="purchase_price"
                    value={@form_purchase_price}
                    phx-change="purchase_price_change"
                    step="0.01"
                    min="0.01"
                    class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                    required
                  />
                </div>

                <div>
                  <label for="selling_price" class="block text-gray-700 font-semibold mb-2">
                    Selling Price (EUR) *
                  </label>
                  <input
                    type="number"
                    id="selling_price"
                    name="selling_price"
                    value={@form_selling_price}
                    phx-change="selling_price_change"
                    step="0.01"
                    min="0"
                    class="w-full border border-gray-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                    required
                  />
                </div>

                <!-- Live Profit Calculation -->
                <div>
                  <label class="block text-gray-700 font-semibold mb-2">Profit (EUR)</label>
                  <div class="w-full bg-gray-100 border border-gray-300 rounded px-3 py-2 text-gray-800 font-semibold">
                    <%= calculate_profit(@form_purchase_price, @form_selling_price) %>
                  </div>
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
                  <%= if @editing_id, do: "Update", else: "Add" %>
                </button>
              </div>
            </form>
          </div>
        <% end %>

        <!-- Products Table -->
        <%= if @products == [] do %>
          <div class="bg-white rounded-lg shadow p-6 text-center">
            <p class="text-gray-600 text-lg">No products yet. Add your first product to get started!</p>
          </div>
        <% else %>
          <div class="bg-white rounded-lg shadow overflow-hidden">
            <table class="w-full">
              <thead class="bg-gray-100 border-b border-gray-200">
                <tr>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Product Name</th>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Purchase Price</th>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Selling Price</th>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Profit</th>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Margin %</th>
                  <th class="px-6 py-3 text-left text-sm font-semibold text-gray-700">Actions</th>
                </tr>
              </thead>
              <tbody>
                <%= for product <- @products do %>
                  <tr class="border-b border-gray-200 hover:bg-gray-50">
                    <td class="px-6 py-4 text-gray-800"><%= product.name %></td>
                    <td class="px-6 py-4 text-gray-800"><%= format_currency(product.purchase_price) %></td>
                    <td class="px-6 py-4 text-gray-800"><%= format_currency(product.selling_price) %></td>
                    <td class="px-6 py-4">
                      <span class="font-semibold text-green-600">
                        <%= format_currency(Product.profit(product)) %>
                      </span>
                    </td>
                    <td class="px-6 py-4">
                      <span class="font-semibold text-blue-600">
                        <%= format_margin(Product.margin_percentage(product)) %>
                      </span>
                    </td>
                    <td class="px-6 py-4 space-x-2">
                      <button
                        phx-click="edit"
                        phx-value-id={product.id}
                        class="text-blue-600 hover:underline text-sm"
                      >
                        Edit
                      </button>
                      <button
                        phx-click="delete"
                        phx-value-id={product.id}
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

          <!-- Summary -->
          <div class="mt-8 grid grid-cols-1 md:grid-cols-3 gap-6">
            <div class="bg-white rounded-lg shadow p-6">
              <h3 class="text-gray-500 text-sm font-semibold mb-2">Total Products</h3>
              <p class="text-3xl font-bold text-gray-800"><%= length(@products) %></p>
            </div>
            <div class="bg-white rounded-lg shadow p-6">
              <h3 class="text-gray-500 text-sm font-semibold mb-2">Total Purchase Cost</h3>
              <p class="text-3xl font-bold text-orange-600">
                <%= format_currency(calculate_total_purchase(@products)) %>
              </p>
            </div>
            <div class="bg-white rounded-lg shadow p-6">
              <h3 class="text-gray-500 text-sm font-semibold mb-2">Total Profit</h3>
              <p class="text-3xl font-bold text-green-600">
                <%= format_currency(calculate_total_profit(@products)) %>
              </p>
            </div>
          </div>
        <% end %>
      </div>
    </div>
    """
  end

  def handle_event("toggle_form", _params, socket) do
    show = socket.assigns.show_form

    {:noreply,
     socket
     |> assign(:show_form, !show)
     |> assign(:editing_id, nil)
     |> assign(:form_name, "")
     |> assign(:form_purchase_price, "")
     |> assign(:form_selling_price, "")
     |> assign(:errors, [])}
  end

  def handle_event("name_change", %{"name" => name}, socket) do
    {:noreply, socket |> assign(:form_name, name)}
  end

  def handle_event("purchase_price_change", %{"purchase_price" => price}, socket) do
    {:noreply, socket |> assign(:form_purchase_price, price)}
  end

  def handle_event("selling_price_change", %{"selling_price" => price}, socket) do
    {:noreply, socket |> assign(:form_selling_price, price)}
  end

  def handle_event("save_product", _params, socket) do
    user = socket.assigns.current_user

    attrs = %{
      "name" => socket.assigns.form_name,
      "purchase_price" => parse_decimal(socket.assigns.form_purchase_price),
      "selling_price" => parse_decimal(socket.assigns.form_selling_price),
      "user_id" => user.id
    }

    case Products.create_product(attrs) do
      {:ok, _product} ->
        products = Products.list_user_products(user.id)

        {:noreply,
         socket
         |> assign(:products, products)
         |> assign(:show_form, false)
         |> assign(:form_name, "")
         |> assign(:form_purchase_price, "")
         |> assign(:form_selling_price, "")
         |> assign(:errors, [])
         |> assign(:success, true)}

      {:error, changeset} ->
        errors = format_changeset_errors(changeset)
        {:noreply, socket |> assign(:errors, errors)}
    end
  end

  def handle_event("edit", %{"id" => id}, socket) do
    product = Products.get_product!(id)

    {:noreply,
     socket
     |> assign(:editing_id, product.id)
     |> assign(:show_form, true)
     |> assign(:form_name, product.name)
     |> assign(:form_purchase_price, Decimal.to_string(product.purchase_price))
     |> assign(:form_selling_price, Decimal.to_string(product.selling_price))}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    user = socket.assigns.current_user
    product = Products.get_product!(id)

    case Products.delete_product(product) do
      {:ok, _} ->
        products = Products.list_user_products(user.id)
        {:noreply, socket |> assign(:products, products)}

      {:error, _} ->
        {:noreply, socket |> assign(:errors, ["Failed to delete product"])}
    end
  end

  defp calculate_profit(purchase, selling) do
    case {parse_decimal(purchase), parse_decimal(selling)} do
      {p, s} when p > 0 ->
        profit = Decimal.sub(s, p)
        "EUR#{Decimal.to_string(Decimal.round(profit, 2))}"

      _ ->
        "EUR0.00"
    end
  end

  defp calculate_total_profit(products) do
    Enum.reduce(products, Decimal.new(0), fn product, acc ->
      profit = Product.profit(product)
      if profit, do: Decimal.add(acc, profit), else: acc
    end)
  end

  defp calculate_total_purchase(products) do
    Enum.reduce(products, Decimal.new(0), fn product, acc ->
      Decimal.add(acc, product.purchase_price)
    end)
  end

  defp format_currency(amount) when is_nil(amount), do: "EUR0.00"

  defp format_currency(amount) when is_binary(amount) do
    format_currency(Decimal.new(amount))
  end

  defp format_currency(amount) do
    "EUR#{Decimal.to_string(Decimal.round(amount, 2))}"
  end

  defp format_margin(nil), do: "N/A"

  defp format_margin(margin) do
    "#{Decimal.to_string(Decimal.round(margin, 1))}%"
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

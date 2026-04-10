defmodule Dolleros.Financials do
  @moduledoc """
  The Financials context.
  """

  import Ecto.Query, warn: false
  alias Dolleros.Repo
  alias Dolleros.Financials.BudgetSetting
  alias Dolleros.Financials.Expense
  alias Dolleros.Financials.BalanceSheet

  # Budget Settings

  @doc """
  Gets the latest budget setting for a user.
  """
  def get_user_budget(user_id) do
    Repo.get_by(BudgetSetting, user_id: user_id)
  end

  @doc """
  Creates or updates a budget setting.
  """
  def set_monthly_budget(user_id, attrs) do
    case get_user_budget(user_id) do
      nil ->
        %BudgetSetting{user_id: user_id}
        |> BudgetSetting.changeset(attrs)
        |> Repo.insert()

      budget ->
        budget
        |> BudgetSetting.changeset(attrs)
        |> Repo.update()
    end
  end

  # Expenses

  @doc """
  Gets all expenses for a user.
  """
  def list_user_expenses(user_id) do
    Repo.all(from e in Expense, where: e.user_id == ^user_id, order_by: [desc: e.expense_date])
  end

  @doc """
  Gets expenses for a user in a specific month.
  """
  def list_user_expenses_by_month(user_id, year, month) do
    start_date = Date.new!(year, month, 1)
    end_date = start_date |> Date.add(Date.days_in_month(start_date) - 1)

    from(e in Expense,
      where:
        e.user_id == ^user_id and e.expense_date >= ^start_date and e.expense_date <= ^end_date,
      order_by: [desc: e.expense_date]
    )
    |> Repo.all()
  end

  @doc """
  Creates an expense.
  """
  def create_expense(attrs \\ %{}) do
    %Expense{}
    |> Expense.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an expense.
  """
  def update_expense(%Expense{} = expense, attrs) do
    expense
    |> Expense.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an expense.
  """
  def delete_expense(%Expense{} = expense) do
    Repo.delete(expense)
  end

  @doc """
  Calculates total expenses for a user in a specific month.
  """
  def calculate_total_expenses_by_month(user_id, year, month) do
    from(e in Expense,
      where: e.user_id == ^user_id,
      select: sum(e.amount)
    )
    |> apply_month_filter(year, month)
    |> Repo.one()
    |> case do
      nil -> Decimal.new(0)
      amount -> amount || Decimal.new(0)
    end
  end

  @doc """
  Calculates total expenses by category for a month.
  """
  def calculate_expenses_by_category(user_id, year, month) do
    start_date = Date.new!(year, month, 1)
    end_date = start_date |> Date.add(Date.days_in_month(start_date) - 1)

    from(e in Expense,
      where:
        e.user_id == ^user_id and e.expense_date >= ^start_date and e.expense_date <= ^end_date,
      group_by: e.category,
      select: {e.category, sum(e.amount)}
    )
    |> Repo.all()
    |> Map.new()
  end

  defp apply_month_filter(query, year, month) do
    start_date = Date.new!(year, month, 1)
    end_date = start_date |> Date.add(Date.days_in_month(start_date) - 1)

    from(e in query,
      where: e.expense_date >= ^start_date and e.expense_date <= ^end_date
    )
  end

  # Balance Sheets

  @doc """
  Gets a balance sheet for a specific month.
  """
  def get_balance_sheet(user_id, year, month) do
    Repo.get_by(BalanceSheet, user_id: user_id, year: year, month: month)
  end

  @doc """
  Gets all balance sheets for a user.
  """
  def list_user_balance_sheets(user_id) do
    Repo.all(
      from bs in BalanceSheet,
        where: bs.user_id == ^user_id,
        order_by: [desc: bs.year, desc: bs.month]
    )
  end

  @doc """
  Creates or updates a balance sheet for a month.
  """
  def create_or_update_balance_sheet(user_id, year, month, attrs) do
    case get_balance_sheet(user_id, year, month) do
      nil ->
        %BalanceSheet{user_id: user_id, year: year, month: month}
        |> BalanceSheet.changeset(attrs)
        |> Repo.insert()

      balance_sheet ->
        balance_sheet
        |> BalanceSheet.changeset(attrs)
        |> Repo.update()
    end
  end

  @doc """
  Generates a balance sheet report for a month.
  """
  def generate_balance_sheet(user_id, year, month) do
    total_profit = Dolleros.Products.calculate_total_profit(user_id)
    total_expenses = calculate_total_expenses_by_month(user_id, year, month)
    total_cost = Dolleros.Products.calculate_total_purchase_cost(user_id)

    attrs = %{
      total_profit: total_profit,
      total_expenses: total_expenses,
      total_cost: total_cost
    }

    create_or_update_balance_sheet(user_id, year, month, attrs)
  end
end

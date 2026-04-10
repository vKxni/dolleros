defmodule Dolleros.Repo do
  use Ecto.Repo,
    otp_app: :dolleros,
    adapter: Ecto.Adapters.Postgres
end

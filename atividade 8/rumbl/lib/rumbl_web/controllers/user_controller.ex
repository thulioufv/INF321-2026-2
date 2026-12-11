defmodule RumblWeb.UserController do
  use RumblWeb, :controller

  alias Rumbl.Accounts
  alias Rumbl.Accounts.User

  # Item 04 da atividade (a ordem importa: authenticate roda antes de authorize_user)
  plug :authenticate when action in [:index, :show, :edit, :update, :delete]
  plug :authorize_user when action in [:edit, :update, :delete]

  def index(conn, _params) do
    users = Accounts.list_users()
    render(conn, :index, users: users)
  end

  def show(conn, %{"id" => id}) do
    user = Accounts.get_user!(id)
    render(conn, :show, user: user)
  end

  def new(conn, _params) do
    changeset = Accounts.change_registration(%User{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"user" => user_params}) do
    case Accounts.register_user(user_params) do
      {:ok, user} ->
        conn
        |> RumblWeb.Auth.login(user)
        |> put_flash(:info, "Usuário #{user.name} criado com sucesso!")
        |> redirect(to: ~p"/users")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def edit(conn, %{"id" => id}) do
    user = Accounts.get_user!(id)
    changeset = Accounts.change_user(user)
    render(conn, :edit, user: user, changeset: changeset)
  end

  def update(conn, %{"id" => id, "user" => user_params}) do
    user = Accounts.get_user!(id)

    case Accounts.update_user(user, user_params) do
      {:ok, user} ->
        conn
        |> put_flash(:info, "Usuário #{user.name} atualizado com sucesso!")
        |> redirect(to: ~p"/users")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, user: user, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    user = Accounts.get_user!(id)
    {:ok, _user} = Accounts.delete_user(user)

    conn
    |> put_flash(:info, "Usuário #{user.name} excluído com sucesso!")
    |> redirect(to: ~p"/users")
  end

  # Function plug: exige login (slide 32)
  defp authenticate(conn, _opts) do
    if conn.assigns.current_user do
      conn
    else
      conn
      |> put_flash(:error, "Você deve estar logado para acessar essa página.")
      |> redirect(to: ~p"/")
      |> halt()
    end
  end

  # Itens 02 e 03 da atividade: só pode mexer na própria conta
  defp authorize_user(conn, _opts) do
    if conn.params["id"] == to_string(conn.assigns.current_user.id) do
      conn
    else
      conn
      |> put_flash(:error, "Você não pode editar outros usuários.")
      |> redirect(to: ~p"/users")
      |> halt()
    end
  end
end

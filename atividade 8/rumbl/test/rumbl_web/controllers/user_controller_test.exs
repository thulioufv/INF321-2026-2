defmodule RumblWeb.UserControllerTest do
  use RumblWeb.ConnCase, async: true

  alias Rumbl.Accounts

  setup do
    {:ok, jose} =
      Accounts.register_user(%{name: "Jose Valim", username: "jose", password: "temppass"})

    {:ok, maria} =
      Accounts.register_user(%{name: "Maria Silva", username: "maria", password: "temppass"})
F
    %{jose: jose, maria: maria}
  end

  defp log_in(conn, user), do: init_test_session(conn, %{user_id: user.id})

  test "visitante não acessa /users nem /users/:id/edit", %{conn: conn, jose: jose} do
    conn1 = get(conn, ~p"/users")
    assert redirected_to(conn1) == ~p"/"
    assert Phoenix.Flash.get(conn1.assigns.flash, :error) =~ "Você deve estar logado para acessar essa página."

    conn2 = get(conn, ~p"/users/#{jose.id}/edit")
    assert redirected_to(conn2) == ~p"/"
    assert conn2.halted
  end

  test "usuário logado edita a própria conta", %{conn: conn, jose: jose} do
    conn = conn |> log_in(jose) |> get(~p"/users/#{jose.id}/edit")
    assert html_response(conn, 200) =~ "Editar usuário"
  end

  test "usuário logado NÃO abre a edição de outro usuário", %{conn: conn, jose: jose, maria: maria} do
    conn = conn |> log_in(jose) |> get(~p"/users/#{maria.id}/edit")

    assert redirected_to(conn) == ~p"/users"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) == "Você não pode editar outros usuários."
    assert conn.halted
  end

  test "usuário logado NÃO consegue dar PUT em outro usuário", %{conn: conn, jose: jose, maria: maria} do
    conn =
      conn
      |> log_in(jose)
      |> put(~p"/users/#{maria.id}", %{"user" => %{"name" => "Hackeada"}})

    assert redirected_to(conn) == ~p"/users"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) == "Você não pode editar outros usuários."
    assert Accounts.get_user!(maria.id).name == "Maria Silva"
  end

  test "usuário logado atualiza a si mesmo", %{conn: conn, jose: jose} do
    conn =
      conn
      |> log_in(jose)
      |> put(~p"/users/#{jose.id}", %{"user" => %{"name" => "Jose Novo"}})

    assert redirected_to(conn) == ~p"/users"
    assert Accounts.get_user!(jose.id).name == "Jose Novo"
  end

  test "usuário logado NÃO apaga outro usuário", %{conn: conn, jose: jose, maria: maria} do
    conn = conn |> log_in(jose) |> delete(~p"/users/#{maria.id}")

    assert redirected_to(conn) == ~p"/users"
    assert Accounts.get_user(maria.id)
  end
end

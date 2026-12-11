defmodule RumblWeb.PageControllerTest do
  use RumblWeb.ConnCase, async: true

  test "visitante em / vai para o login", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert redirected_to(conn) == ~p"/sessions/new"
  end

  test "usuário logado em / vai para a lista de usuários", %{conn: conn} do
    {:ok, user} =
      Rumbl.Accounts.register_user(%{name: "Jose Valim", username: "jose", password: "temppass"})

    conn = conn |> init_test_session(%{user_id: user.id}) |> get(~p"/")
    assert redirected_to(conn) == ~p"/users"
  end
end

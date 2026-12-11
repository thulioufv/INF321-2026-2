defmodule RumblWeb.SessionControllerTest do
  use RumblWeb.ConnCase, async: true

  alias Rumbl.Accounts

  setup do
    {:ok, jose} =
      Accounts.register_user(%{name: "Jose Valim", username: "jose", password: "temppass"})

    %{jose: jose}
  end

  defp login_params(user, pass),
    do: %{"session" => %{"username" => user, "password" => pass}}

  test "GET /sessions/new mostra o formulário", %{conn: conn} do
    assert html_response(get(conn, ~p"/sessions/new"), 200) =~ "Entrar"
  end

  test "login com credenciais corretas", %{conn: conn, jose: jose} do
    conn = post(conn, ~p"/sessions", login_params("jose", "temppass"))

    assert redirected_to(conn) == ~p"/users"
    assert get_session(conn, :user_id) == jose.id
  end

  test "login com senha errada", %{conn: conn} do
    conn = post(conn, ~p"/sessions", login_params("jose", "errada"))

    assert html_response(conn, 200) =~ "Usuário ou senha inválidos."
    assert get_session(conn, :user_id) == nil
  end

  test "logout derruba a sessão", %{conn: conn} do
    conn = post(conn, ~p"/sessions", login_params("jose", "temppass"))
    assert html_response(get(recycle(conn), ~p"/users"), 200)

    conn = delete(recycle(conn), ~p"/sessions/1")
    assert redirected_to(conn) == ~p"/"

    conn = get(recycle(conn), ~p"/users")
    assert redirected_to(conn) == ~p"/"
  end
end

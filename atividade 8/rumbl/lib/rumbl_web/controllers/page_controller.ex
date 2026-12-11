defmodule RumblWeb.PageController do
  use RumblWeb, :controller

  def home(conn, _params) do
    if conn.assigns.current_user do
      redirect(conn, to: ~p"/users")
    else
      redirect(conn, to: ~p"/sessions/new")
    end
  end
end

defmodule Rumbl.AccountsTest do
  use Rumbl.DataCase, async: true

  alias Rumbl.Accounts
  alias Rumbl.Accounts.User

  @valid %{name: "Jose Valim", username: "jose", password: "temppass"}

  test "register_user/1 guarda o hash e não a senha pura" do
    assert {:ok, %User{} = user} = Accounts.register_user(@valid)
    assert user.password_hash =~ "pbkdf2"
    refute user.password_hash == "temppass"
  end

  test "register_user/1 rejeita senha curta" do
    assert {:error, changeset} = Accounts.register_user(%{@valid | password: "123"})
    assert %{password: [_]} = errors_on(changeset)
  end

  test "authenticate_by_username_and_pass/2" do
    {:ok, user} = Accounts.register_user(@valid)

    assert {:ok, %User{id: id}} = Accounts.authenticate_by_username_and_pass("jose", "temppass")
    assert id == user.id
    assert {:error, :unauthorized} = Accounts.authenticate_by_username_and_pass("jose", "errada")
    assert {:error, :not_found} = Accounts.authenticate_by_username_and_pass("ninguem", "x")
  end
end

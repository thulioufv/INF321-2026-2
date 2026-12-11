defmodule Rumbl.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :name, :string
    field :username, :string
    field :password, :string, virtual: true
    field :password_hash, :string

    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:name, :username])
    |> validate_required([:name, :username], message: "O Username não pode ficar em branco")
    |> validate_length(:username,
      min: 1,
      max: 20,
      message: "O Username deve ter entre 1 e 20 caracteres"
    )
    |> validate_format(:username, ~r/^[a-zA-Z0-9_]+$/,
      message: "O Username deve conter apenas letras, números e underlines (sem espaços ou caracteres especiais)."
    )
    |> unique_constraint(:username, message: "Username já está em uso.")
  end

  def registration_changeset(user, params) do
    user
    |> changeset(params)
    |> cast(params, [:password])
    |> validate_required([:password], message: "Não pode ficar em branco.")
    |> validate_length(:password, min: 6, max: 100, message: "A sennha deve ter entre 6 e 100 caracteres.")
    |> put_pass_hash()
  end

  defp put_pass_hash(changeset) do
    case changeset do
      %Ecto.Changeset{valid?: true, changes: %{password: pass}} ->
        put_change(changeset, :password_hash, Pbkdf2.hash_pwd_salt(pass))

      _ ->
        changeset
    end
  end
end

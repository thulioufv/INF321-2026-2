defmodule Rumbl.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :name, :string
    field :username, :string

    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:name, :username])
    |> validate_required([:name, :username], message: "não pode ficar em branco")
    |> validate_length(:username,
         min: 1,
         max: 20,
         message: "deve ter entre 1 e 20 caracteres"
       )
    |> validate_format(:username, ~r/^[a-zA-Z0-9_]+$/,
         message: "deve conter apenas letras, números e underlines (sem espaços ou caracteres especiais)"
       )
    |> unique_constraint(:username, message: "já está em uso")
  end
end

defmodule MyApp.Projects.Project do
  use Ash.Resource,
    domain: MyApp.Projects,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshGraphql.Resource]

  postgres do
    table "projects"
    repo MyApp.Repo
  end

  graphql do
    type :project
  end

  actions do
    defaults [:read, :update, :destroy]

    create :create do
      primary? true
      accept [:name]
    end
  end

  policies do
    policy action_type([:read]) do
      authorize_if relates_to_actor_via(:users)
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      allow_nil? false
      public? true
    end

    timestamps(public?: true)
  end

  relationships do
    many_to_many :users, MyApp.Accounts.User do
      through MyApp.Projects.ProjectUser
      public? true
    end
  end
end

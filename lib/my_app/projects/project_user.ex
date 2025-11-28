defmodule MyApp.Projects.ProjectUser do
  use Ash.Resource,
    domain: MyApp.Projects,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshGraphql.Resource]

  postgres do
    table "project_users"
    repo MyApp.Repo
  end

  graphql do
    type :project_user
  end

  actions do
    defaults [:read, :update, :destroy]

    create :create do
      primary? true
      accept [:project_id, :user_id]
    end
  end

  attributes do
    uuid_primary_key :id

    timestamps(public?: true)
  end

  relationships do
    belongs_to :project, MyApp.Projects.Project do
      allow_nil? false
      public? true
    end

    belongs_to :user, MyApp.Accounts.User do
      allow_nil? false
      public? true
    end
  end
end

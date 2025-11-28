defmodule MyApp.Projects.Log do
  use Ash.Resource,
    domain: MyApp.Projects,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshGraphql.Resource],
    notifiers: [AshGraphql.Subscription.Notifier]

  postgres do
    table "logs"
    repo MyApp.Repo
  end

  graphql do
    type :log
  end

  actions do
    defaults [:read, :update, :destroy]

    create :create do
      primary? true
      accept [:level, :message, :project_id]
    end
  end

  policies do
    policy actor_absent() do
      forbid_if always()
      access_type :strict
    end

    policy action_type([:read]) do
      authorize_if relates_to_actor_via([:project, :users])
    end
  end

  attributes do
    uuid_primary_key :id
    attribute :level, :string, allow_nil?: false, public?: true
    attribute :message, :string, allow_nil?: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :project, MyApp.Projects.Project do
      allow_nil? false
      public? true
    end
  end
end

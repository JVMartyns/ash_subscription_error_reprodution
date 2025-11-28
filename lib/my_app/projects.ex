defmodule MyApp.Projects do
  use Ash.Domain, otp_app: :my_app, extensions: [AshAdmin.Domain, AshGraphql.Domain]

  alias MyApp.Projects.Project
  alias MyApp.Projects.ProjectUser

  admin do
    show? true
  end

  graphql do
    queries do
    end

    mutations do
    end

    subscriptions do
      pubsub MyAppWeb.Endpoint

      subscribe MyApp.Projects.Log, :log_created do
        action_types [:create]
      end
    end
  end

  resources do
    resource Project
    resource ProjectUser
    resource MyApp.Projects.Log
  end
end

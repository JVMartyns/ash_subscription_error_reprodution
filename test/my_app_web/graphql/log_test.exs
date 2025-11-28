defmodule MyAppWeb.Graphql.LogTest do
  use MyAppWeb.ConnCase, async: false

  use Absinthe.Phoenix.SubscriptionTest,
    schema: MyAppWeb.GraphqlSchema

  import Phoenix.ChannelTest

  @endpoint MyAppWeb.Endpoint

  @subscription_log_created """
  subscription LogCreated($filter: LogFilterInput) {
    logCreated(filter: $filter) {
      created {
        id
        level
        message
        projectId
        insertedAt
        updatedAt
      }
    }
  }
  """

  test "using ChannelTest" do
    user =
      Ash.Seed.seed!(MyApp.Accounts.User, %{
        email: "user@email.com",
        hashed_password: Bcrypt.hash_pwd_salt("password", log_rounds: 1)
      })

    project =
      MyApp.Projects.Project
      |> Ash.Changeset.for_create(:create, %{
        name: "Test Project"
      })
      |> Ash.create!(authorize?: false)

    # Associate user with project
    MyApp.Projects.ProjectUser
    |> Ash.Changeset.for_create(:create, %{
      user_id: user.id,
      project_id: project.id
    })
    |> Ash.create!(authorize?: false)

    {:ok, token, _claims} = AshAuthentication.Jwt.token_for_user(user)

    # Establish socket connection
    {:ok, socket} =
      Phoenix.ChannelTest.connect(MyAppWeb.GraphqlSocket, %{"authorization" => "Bearer #{token}"})

    # join socket to channel to allows the test to interact with the subscription
    {:ok, socket} = Absinthe.Phoenix.SubscriptionTest.join_absinthe(socket)

    # Subscribe to the LogCreated subscription
    socket
    |> push_doc(@subscription_log_created)
    |> assert_reply(:ok, %{subscriptionId: _sub_id}, 500)

    log =
      MyApp.Projects.Log
      |> Ash.Changeset.for_create(:create, %{
        level: "info",
        message: "This is a test log",
        project_id: project.id
      })
      |> Ash.create!(authorize?: false)

    assert_push("subscription:data", push, 500)

    assert push[:result][:data]["logCreated"]["created"]["id"] == log.id
  end

  test "using Absinthe.run" do
    user =
      Ash.Seed.seed!(MyApp.Accounts.User, %{
        email: "user@email.com",
        hashed_password: Bcrypt.hash_pwd_salt("password", log_rounds: 1)
      })

    project =
      MyApp.Projects.Project
      |> Ash.Changeset.for_create(:create, %{
        name: "Test Project"
      })
      |> Ash.create!(authorize?: false)

    # Associate user with project
    MyApp.Projects.ProjectUser
    |> Ash.Changeset.for_create(:create, %{
      user_id: user.id,
      project_id: project.id
    })
    |> Ash.create!(authorize?: false)

    assert {:ok, %{"subscribed" => topic}} =
             Absinthe.run(
               @subscription_log_created,
               MyAppWeb.GraphqlSchema,
               context: %{actor: user, pubsub: MyAppWeb.Endpoint}
             )

    log =
      MyApp.Projects.Log
      |> Ash.Changeset.for_create(:create, %{
        level: "info",
        message: "This is a test log",
        project_id: project.id
      })
      |> Ash.create!(authorize?: false)

    assert_receive {^topic, %{data: subscription_data}}

    assert subscription_data["logCreated"]["created"]["id"] == log.id
  end
end

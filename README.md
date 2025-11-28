# MyApp

To start your Phoenix server:

- Run `mix setup` to install and setup dependencies
- Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

# How to Run Tests to reproduce Errors

```elixir
mix test test/my_app_web/graphql/log_test.exs
```

The first test use Phoenix.ChannelTestfailt and fails because the actor is not extracted from the bearer token.

```elixir
17:17:37.072 [debug] MyApp.Projects.Log.read


Policy Breakdown
unknown actor

  Policy | ?:
    condition: actor is not present

  Policy | ?:
    condition: action.type == :read
17:17:37.080 [debug] -- Absinthe Phoenix Reply --
{:error, %{errors: [%{message: "unauthorized", locations: [%{line: 2, column: 3}]}]}}
----------------------------
```

---

The second test uses Ash.run passing the actor directly in context, but fail with exception:

```elixir
17:17:36.837 [debug] Successful authorization: MyApp.Projects.Log.read

Generated Filter:
exists(project.users, id == "d26cadfc-17ae-4d89-9d66-a23942358fe9")
Policy Breakdown
  user: %{id: "d26cadfc-17ae-4d89-9d66-a23942358fe9"}

  Policy | ?:
    condition: actor is not present

  Policy | 🔎:

    condition: action.type == :read

    authorize if: record.project.users == actor | exists(project.users, [id: "d26cadfc-17ae-4d89-9d66-a23942358fe9"]) | ✓ | 🔎


17:17:36.843 [error] `nil` is not a Spark DSL module.


    nil.persisted(:relationships_by_name)
    (spark 2.3.14) lib/spark/dsl/extension.ex:142: Spark.Dsl.Extension.persisted!/3
    (ash 3.10.0) lib/ash/resource/info.ex:364: Ash.Resource.Info.relationship/2
    (ash 3.10.0) lib/ash/resource/info.ex:834: Ash.Resource.Info.related/2
    (ash 3.10.0) lib/ash/filter/filter.ex:4490: Ash.Filter.do_hydrate_refs/2
    (ash 3.10.0) lib/ash/filter/filter.ex:3984: Ash.Filter.do_hydrate_refs/2
    (ash 3.10.0) lib/ash/expr/expr.ex:39: Ash.Expr.eval/2
    (ash_graphql 1.8.4) lib/graphql/resolver.ex:660: anonymous fn/4 in AshGraphql.Graphql.Resolver.resolve/2
    (elixir 1.18.4) lib/enum.ex:2546: Enum."-reduce/3-lists^foldl/2-0-"/3
    (ash_graphql 1.8.4) lib/graphql/resolver.ex:659: anonymous fn/9 in AshGraphql.Graphql.Resolver.resolve/2
    (elixir 1.18.4) lib/enum.ex:1722: anonymous fn/3 in Enum.map/2
    (stdlib 6.2) maps.erl:860: :maps.fold_1/4
    (elixir 1.18.4) lib/enum.ex:2558: Enum.map/2
    (ash_graphql 1.8.4) lib/graphql/resolver.ex:615: AshGraphql.Graphql.Resolver.resolve/2
    (absinthe 1.9.0) lib/absinthe/phase/document/execution/resolution.ex:234: Absinthe.Phase.Document.Execution.Resolution.reduce_resolution/1
    (absinthe 1.9.0) lib/absinthe/phase/document/execution/resolution.ex:189: Absinthe.Phase.Document.Execution.Resolution.do_resolve_field/3
    (absinthe 1.9.0) lib/absinthe/phase/document/execution/resolution.ex:174: Absinthe.Phase.Document.Execution.Resolution.do_resolve_fields/6
    (absinthe 1.9.0) lib/absinthe/phase/document/execution/resolution.ex:145: Absinthe.Phase.Document.Execution.Resolution.resolve_fields/4
    (absinthe 1.9.0) lib/absinthe/phase/document/execution/resolution.ex:88: Absinthe.Phase.Document.Execution.Resolution.walk_result/5
    (absinthe 1.9.0) lib/absinthe/phase/document/execution/resolution.ex:67: Absinthe.Phase.Document.Execution.Resolution.perform_resolution/3
```

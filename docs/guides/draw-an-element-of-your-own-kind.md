# Draw an element of your own kind

This page shows how to have `RiddlerLiveView.Journey` draw an element whose
kind the package does not, and what the visitor can do on a screen that
carries one nothing draws. It uses the branch-library onboarding: a screen
that asks a new branch's staff to choose the branch on a map.

It assumes the component is embedded as in [Render a Journey in a
LiveView](render-a-journey.md).

## What the package does with a kind it does not know

The package draws the element kinds riddler presents: `heading`, `text`,
`image`, `divider`, `link`, `text_question`, `secret_question`,
`choice_question`, `boolean_question`, `button`, `group` and `row`. An element
of any other `"type"` is not drawn, and the visitor may not submit the screen
it is on, because a visitor who is moved on from a screen they saw only part
of has answered something they did not see. In place of the element the
component draws a notice above the screen's elements, a status region saying
that part of the screen cannot be shown, and draws every button disabled with
`data-riddler-blocked`. The component also refuses the submit whatever a
browser sends: a disabled button is the browser's to honour.

Say what the notice says with the `unknown_text` assign.

## Put your kind in a type set

riddler knows your kind only in a call that is passed the set holding it. Write
the kind, a module implementing `Riddler.Screens.Type`, and a set, a module
implementing `Riddler.Screens.TypeSet` whose `name/0` is
`<host>.<name>/<n>` and whose `types/0` names the kind:

```elixir
defmodule Library.OnboardingKinds do
  @behaviour Riddler.Screens.TypeSet

  @impl true
  def name, do: "library.onboarding/1"

  @impl true
  def types, do: %{"branch_map" => Library.OnboardingKinds.BranchMap}

  @impl true
  def schema("branch_map") do
    %{
      "type" => "object",
      "required" => ["type", "key", "label"],
      "properties" => %{
        "type" => %{"const" => "branch_map"},
        "key" => %{"type" => "string"},
        "label" => %{"type" => "string"}
      }
    }
  end
end

defmodule Library.OnboardingKinds.BranchMap do
  @behaviour Riddler.Screens.Type

  @impl true
  def fields, do: %{required: [:label], optional: []}

  @impl true
  def validate(_element), do: []
end
```

Pass the set wherever your host admits, validates or presents a document that
carries the kind. riddler presents a screen showing the kind, with the fields
its module names, only to a call that is passed the set and names it among the
sets the client supports; to any other it answers a waiting answer whose
`"reason"` is `"unsupported_elements"`.

## Name your set to the component, and export present/2

The component names the sets it draws to your host on every present: the
package's own, `riddler.screens/1` and `riddler.screens/2`, then each set in
its `sets` assign. Pass your set there, and your function component in the
`components` assign, a map whose keys are element types and whose values are
your function components, each of arity 1:

```heex
<.live_component
  module={RiddlerLiveView.Journey}
  id="onboarding"
  journey={@journey}
  host={Library.OnboardingHost}
  access={Library.BranchAccess}
  actor={@staff_id}
  sets={[Library.OnboardingKinds]}
  components={%{"branch_map" => &LibraryWeb.Elements.branch_map/1}}
/>
```

Then export the optional `present/2` of `Riddler.Journey.Host`. The component
calls it in place of `present/1`, and again after each submit and back, with
`%{"supports" => names}`. Pass the names on, with your set under `"sets"`, in
the options of the screen status you present:

```elixir
@impl true
def present(journey, opts) do
  opts = Map.put(opts, "sets", [Library.OnboardingKinds])

  with {:ok, execution} <- Library.Executions.fetch(journey),
       status = Library.Executions.status_with(execution, opts),
       {:ok, answer} <- Journey.present(execution.document, status, execution.root) do
    {:ok, execution.scope, answer}
  else
    _missing -> {:error, :no_such_journey}
  end
end
```

Here `Library.Executions.status_with/2` is the host's own: where the execution
is on a screen, it answers `{:screen, key, options}` with `opts` merged into
the options the execution keeps, such as `"back"`, and any other status as it
is.

Where `Riddler.Journey.present/3` answers the `unsupported_elements` waiting
answer, your `present/2` may answer a screen of its own in its place. A host
with a `re_present` function does the same with the draft's `"supports"`.

A host that exports no `present/2` is called with `present/1`, and the
component fits its answer with `Riddler.Journey.fit/2`, which knows riddler's
own sets alone, so a screen showing your kind is drawn as that waiting answer
whatever the `sets` assign holds. So is a screen your `present/2` presents
while the `sets` assign does not name your set: the component never draws your
kind's element without its set named.

**Changed in riddler_live_view 0.3.0.** Before it, the component map alone drew
your kind on a host that exported `present/1` only. From 0.3.0, a host that
draws its own kind passes its type set: put the set in the `sets` assign, and
export `present/2` passing the names it is handed on to `present/3` with the
set under `"sets"`, as above.

## Write the function component

The component is called with exactly these assigns: `element`, `moves`,
`findings`, `finding_text`, `blocked_by` and `id_prefix`. It is called as a
plain function, so the defaults of any `attr` it declares are not applied. A
kind the map names is a kind the component knows, so a screen carrying one is
not blocked.

A function component for the branch map reads what the element carries and
draws a form control named by the element's key, with an `id` that opens on
`id_prefix`, as the package's own components' do, so that two Journeys on one
page carry no `id` twice:

```elixir
defmodule LibraryWeb.Elements do
  use Phoenix.Component

  def branch_map(assigns) do
    ~H"""
    <label
      class="branch-map"
      data-riddler-element="branch_map"
      data-riddler-key={@element["key"]}
    >
      {@element["label"]}
      <select id={"#{@id_prefix}-element-#{@element["key"]}"} name={@element["key"]}>
        <option :for={branch <- Library.Branches.open()} value={branch.id}>
          {branch.name}
        </option>
      </select>
    </label>
    """
  end
end
```

Put `data-riddler-element` and `data-riddler-key` on the markup, as the
package's own components do, so a stylesheet and a test select on your kind
the way they select on the others. The component map may not name a kind the
package draws: that raises `ArgumentError` when the screen is drawn, as does a
value that is not a function of one argument.

Your component is handed every finding of a refused submit. A finding whose
`element_key` is your element's key is yours to draw: the frame draws it not
at all, so it is drawn once.

## What a submit carries for your kind

The form's value under the element's `"key"` is the element's response: the
`<select>` above, named by its key, answers `"B-12"` under `"pickup_branch"`.
The component hands the host's `submit/2` that value, a string, in
`"responses"` under the key, and carries no response for a key the form sent no
value under. It hands on nothing else the form carries.

## Draw the notice yourself

A host that draws screens with the function components instead of the
LiveComponent asks which kinds nothing draws with
`RiddlerLiveView.Components.unknown_kinds/2`, passing the screen and the same
component map. It answers each kind once, in the order the screen carries
them, and `[]` where every element is drawn. Refuse the submit of a screen
that answers anything else. Pass the frame the same map in its `components`
attribute, so it leaves a finding naming your element to your component.

## See also

- `RiddlerLiveView.Journey`, "The sets of element types", for what the
  component names and when it fits an answer.
- `RiddlerLiveView.Components`, "Elements of a kind the package does not
  draw", for the notice and the buttons it blocks.
- [Render a Journey in a LiveView](render-a-journey.md) for the component.

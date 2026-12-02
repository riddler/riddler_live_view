defmodule RiddlerLiveView.Journey do
  @moduledoc """
  The LiveComponent a host's LiveView embeds to show one Journey.

  A host names the Journey and its own two modules, and this component does
  the rest of a visit: it asks the host where the Journey is, draws what
  `Riddler.Journey.present/3` answers for it, and hands back what the
  visitor submits. It steps nothing and stores nothing: every step is the
  host's, through the four callbacks of `Riddler.Journey.Host`.

      <.live_component
        module={RiddlerLiveView.Journey}
        id="registration"
        journey={@journey}
        host={Library.RegistrationHost}
        access={Library.PatronAccess}
        actor={@patron_id}
      />

  ## Assigns

    * `id` - required, as for every LiveComponent; it is also the prefix of
      every `id` the component's markup derives, unless `id_prefix` says
      otherwise, so two Journeys on one page carry no `id` twice.
    * `journey` - required, the host's name for the Journey, which the
      component passes to the host and never reads.
    * `host` - required, the host's module implementing
      `Riddler.Journey.Host`.
    * `access` - required, the host's module implementing
      `Riddler.Journey.Access`.
    * `actor` - who is asking, the host's own value, which the component
      hands to the access check and never reads.
    * `components` - the component map `RiddlerLiveView.Components.elements/1`
      takes, for the host's own element kinds.
    * `sets` - the host's own type sets, a list of modules implementing
      `Riddler.Screens.TypeSet`, `[]` by default: the sets holding the kinds
      its component map draws, whose names the component sends the host
      beside the package's own, as "The sets of element types" says.
    * `finding_text` and `unknown_text` - passed to the components, as
      `RiddlerLiveView.Components` describes them.
    * `time_zone` - the visitor's time zone, a name the host's configured
      `Calendar.TimeZoneDatabase` resolves, such as `"America/Denver"`:
      a datetime question is drawn as a datetime-local input in it, and the
      offset is added to what the visitor submits, as "A submit" says.
      Where it is nil, or the host's database does not resolve it, a
      datetime question is a plain text input and its value is handed on
      as typed.
    * `waiting_text` and `done_text` - the sentence drawn while the
      execution waits and once it is done.
    * `refused_text` - the sentence drawn in place of a Journey the visitor
      may not see.
    * `id_prefix` - the prefix of every `id` the markup derives, in place of
      `id`.
    * `class` - classes added to the component's own.
    * `re_present` - optional, a function of two arguments the host supplies
      to answer the screen drawn again for what the visitor has typed but
      not sent, as "A re-present" says. Where it is nil, the default, the
      form carries no change event and nothing is drawn again before a
      submit.

  `send_update(RiddlerLiveView.Journey, id: id, refresh: true)` asks the
  host again where the Journey is and draws the answer; any other update
  keeps the answer drawn.

  ## What is drawn

  The component asks the host where the Journey is when it mounts, as "The
  sets of element types" says, and draws what it answers:

    * a screen as a form: `RiddlerLiveView.Components.frame/1` around
      `RiddlerLiveView.Components.elements/1`, then the Back control where
      the moves offer it;
    * waiting as a paragraph with `role="status"`, carrying the answer's
      `"reason"` as `data-riddler-reason`; where the answer carries
      `"retry_after_ms"`, the component sets a LiveView timer,
      `Phoenix.LiveView.send_update_after/4` to itself on a connected
      socket, and asks the host again when it fires; a new answer cancels a
      timer still pending; the component waits at most 4294967295
      milliseconds, about 49.7 days, its own ceiling, so a longer
      `"retry_after_ms"` waits that long;
    * done as a paragraph; the answer's `"result"` is the host's and is not
      drawn.

  The component's root carries `data-riddler-journey`, and
  `data-riddler-state` with the answer's `"state"`.

  ## The sets of element types

  riddler fits a presented answer to the sets of element types a client
  supports, as `Riddler.Journey.Host` describes. This component is the
  client: on every present and re-present it names the package's own sets,
  `"riddler.screens/1"` and `"riddler.screens/2"`, the kinds its components
  draw, a `group` and a `row` among them, followed by the name of each of
  the host's sets in the `sets` assign, in that order.

    * Where the host's module exports the optional `present/2`, the
      component calls it with `%{"supports" => names}` in place of
      `present/1`, and draws its answer as the host answered it: the host
      fits it, passing the names on to `Riddler.Journey.present/3` with its
      own set modules under `"sets"`, and may answer a fallback screen of its
      own in place of the refusal.
    * Where it does not, the component calls `present/1`, as before, and fits
      its answer with `Riddler.Journey.fit/2` over the same names before it
      draws it. `fit/2` knows riddler's own sets alone, so an element of a
      host's kind in that answer is the refusal below, whatever the `sets`
      assign holds: a host whose documents carry kinds of its own exports
      `present/2`.

  An answer riddler fitted and could not draw for these names is a waiting
  answer whose `"reason"` is `"unsupported_elements"`, with no
  `"retry_after_ms"`. It is drawn as any waiting answer is, with
  `data-riddler-reason="unsupported_elements"`, and sets no timer. A host
  that names no set of its own is handed any screen showing its kind as this
  refusal, so the component never draws such an element without its set
  named.

  Where the Journey is after a submit or a back is drawn the same way: where
  the host exports `present/2`, the component asks it again once the host's
  `submit/2` or `back/2` answers `{:ok, answer}`, and draws what `present/2`
  answers in place of that answer; where it does not, it fits that answer
  with `Riddler.Journey.fit/2`. A re-present's draft carries the same names,
  as "A re-present" says.

  ## Who may see the Journey

  The component asks `Riddler.Journey.Access.check/4` of the host's access
  module, with the `actor` and the scope the host's `present/1`, or
  `present/2`, answered, each time before it shows or steps the Journey:

    * with `:present`, after `present/1`, or `present/2`, answers and before
      anything of the answer is drawn: on mount, on a refresh and on each
      retry of a waiting answer;
    * with `:present`, before every call of the host's `re_present`
      function, as "A re-present" says;
    * with `:submit`, before every call of the host's `submit/2`;
    * with `:back`, before every call of the host's `back/2`.

  It asks every time rather than once because whether an actor belongs to
  a scope is the host's, and can change while the Journey is open: a
  membership the host revokes after the mount refuses the next submit. A
  change to the `journey`, `host`, `access` or `actor` assign asks the
  host where the Journey is and the check again, as on mount.

  A refused check draws one refusal, a paragraph carrying
  `data-riddler-refused` with the `refused_text`, and nothing of the
  Journey, and no submit or back reaches the host after it. A host callback
  that answers `{:error, :no_such_journey}` draws the same refusal, so the
  markup does not say whether the Journey exists or is not the visitor's.
  It is the markup that is the same, not the work behind it: an unknown
  Journey is answered by the host's `present/1`, or `present/2`, before any
  check is asked, and a forbidden one by the check after it.

  A component given no `access`, or an `access` that is not a loaded module
  exporting `member?/2`, raises `ArgumentError` when it mounts: that is the
  host's wiring, never a visitor's input, and no refusal is drawn for it.

  ## A host that answers outside its contract

  The component does not crash the LiveView on any of these:

    * a host callback, or the access module's callbacks, that raise, throw
      or exit;
    * a host answer that is not one `Riddler.Journey.Host` names;
    * an answer that is not of a shape `Riddler.Journey.present/3` gives:
      a `"state"` other than `"screen"`, `"waiting"` and `"done"`, or a
      screen answer without a `"screen"` map carrying a string `"key"` and
      an `"elements"` list of maps, without a `"moves"` map, or with a
      `"progress"` that is not a map, or a waiting answer whose
      `"retry_after_ms"` is not an integer of 0 or more;
    * an answer, or a list of findings, whose markup raises when it is
      rendered: the component renders it once, inside this guard, before
      it draws it.

  On `present/1` and `present/2` asked when the component mounts or
  refreshes, and on the access check, the component draws the refusal; on
  `submit/2`, `back/2`, `present/2` asked after either, and the host's
  `re_present` function it keeps what is drawn. Either way it logs one
  error line naming the callback and the kind of failure, the exception's
  module, `threw`, `exited` or that the answer is outside its contract, and
  never the exception's message, the answer or the event's parameters, any
  of which may carry what the visitor typed. The retry timer a drawn
  answer sets takes only a `"retry_after_ms"` these checks passed, capped
  as "What is drawn" says. Anything else that raises is not caught here:
  a component map `RiddlerLiveView.Components.elements/1` refuses, or an
  option of the wrong type the host passes, is the host's wiring.

  ## A submit

  When the visitor presses a button, the component builds riddler's submit
  from the presented answer and the form, never from the form alone:

    * `"screen"` is the key of the screen presented, and a form sent from
      another screen is refused;
    * `"outcome"` is the pressed button's, and is refused unless the moves
      presented list it and a button presented on the screen raises it;
    * `"responses"` carries a response for each question presented on the
      screen, inside a group or a row as on the screen's own list, keyed by
      the question's `"key"`, and the form's value under the key of each
      presented element of a kind the component map names, where the form
      carries one; nothing else the form carries is handed
      on. The pressed button's outcome arrives under `"outcome"` and the
      screen's key under `"riddler-screen"`, so a question keyed
      `"outcome"` cannot be read from the form.

  A boolean question's submitted `"true"` becomes `true`, and an unticked
  one `false`, since riddler validates a boolean response as one of those.
  A choice question under `"many"` with nothing ticked sends `[]`. A secret
  question's empty field is left out of the responses, so a value already
  held stays held and an empty one is never handed on.

  A text question of the `"datetime"` format, where a `time_zone` is in
  hand, is drawn as a datetime-local input, which submits a wall time with
  no offset, `YYYY-MM-DDTHH:MM` or `YYYY-MM-DDTHH:MM:SS`. The component reads
  it in the visitor's zone and hands on riddler's datetime: the wall time as
  submitted with the offset in force in that zone at that moment appended,
  `+HH:MM` or `-HH:MM`, or `Z` where the offset is zero. A wall time the zone
  skips, when the clocks go forward, is read with the offset in force before
  the change, so `02:30` on the morning the clocks in Denver go from `02:00`
  to `03:00` names the instant the clocks there show as `03:30`. A wall time
  the zone passes twice, when the clocks go back, is read with the offset in
  force first, the earlier of the two instants. Anything else under the
  question's key, an empty field, a value that already carries an offset or
  one that is not a wall time, is handed on unchanged, for riddler to
  validate.

  A screen carrying an element nothing draws, as
  `RiddlerLiveView.Components.unknown_kinds/2` answers, is refused whatever
  the browser sends. The submit is then checked by
  `Riddler.Journey.decode_submit/1` and handed to the host's `submit/2`. The
  host validates the responses with `Riddler.Screens.validate_screen/4`,
  passing the key of the button whose outcome the submit names, which the
  host finds in its own document: a form submit carries the pressed
  button's `name` and `value` and nothing else of it.

  A host's `{:ok, answer}` is drawn in place of the screen, as "The sets of
  element types" says. Its
  `{:error, findings}` is drawn beside the questions they name, and focus
  moves to the first finding on every refusal, the same first finding
  included. Back is handled the same way: the back request is refused unless
  it names the screen presented and the moves offered back, and then goes to
  the host's `back/2`.

  A refused submit or back request calls no host callback and changes
  nothing drawn.

  ## A re-present

  An element whose `"condition"` reads a response given on the same screen
  is shown or hidden by what the visitor types there, but riddler resolves
  the screen only when it is presented. A host that wants the screen drawn
  again as the visitor types passes `re_present`, a function of the
  Journey's name and the draft:

      <.live_component
        module={RiddlerLiveView.Journey}
        id="registration"
        journey={@journey}
        host={Library.RegistrationHost}
        access={Library.PatronAccess}
        actor={@patron_id}
        re_present={&Library.RegistrationHost.re_present/2}
      />

  With it, the form carries `phx-change="change"`, and each change event the
  browser sends is handled so:

    * the event must name the screen drawn, as a submit must; one from
      another screen, or one while no screen is drawn, is refused and calls
      nothing;
    * the access check is asked with `:present`, the operation of showing,
      before the host's function is called; a refused check draws the one
      refusal, as on mount;
    * the host's function is called with the Journey's name and the draft,
      a map of `"screen"`, the key of the screen drawn, `"responses"`,
      built from the form exactly as a submit's are, the visitor's offset
      added to a datetime included, with every secret question left out,
      and `"supports"`, the names "The sets of element types" says, which
      the host passes on to riddler as its `present/2` does;
    * where the host's module does not export `present/2`, the answer is
      fitted with `Riddler.Journey.fit/2` before anything below is read of
      it, as `present/1`'s is;
    * an answer `{:ok, answer}` whose answer is a screen of the shape
      `present/1`'s is, with the key of the screen drawn, is drawn in place
      of it, with the draft's values drawn in its questions so that no input
      that carries a value loses what the visitor typed; a secret question's
      input carries none, but its element is drawn by its `"key"`, so a
      re-present that reveals or hides an element before it does not draw
      it again, and a typed PIN stays; a re-present that changes the
      secret question itself draws it again, and may clear the PIN; a host
      kind's element is handed the
      raw form value under its key as its `"value"`; the findings of an
      earlier refusal are not drawn again, since a draft is not validated;
    * an answer that is the waiting refusal `"unsupported_elements"`,
      fitted or answered so, is drawn as that waiting answer;
    * an answer `{:error, :no_such_journey}` draws the refusal; any other
      answer, a screen of another key, any other waiting answer or a done
      answer included, keeps what is drawn and logs one line, as an answer
      of `submit/2` outside its contract does.

  A re-present steps nothing: the host's `submit/2` and `back/2` are not
  called, and the Journey is where it was. A button the re-presented screen
  shows, and whose outcome its moves list, is then pressed and submitted as
  any other. The draft is the browser's, so the host's `submit/2` is what
  bounds that outcome: a host with a `re_present` checks the outcome
  against the moves resolved with the submitted responses in the root,
  `%{"context" => context, "responses" => submit["responses"]}`, so that a
  button the draft revealed is accepted only where the submitted responses
  reveal it too; resolved with the context alone, a button whose condition
  reads a response is hidden and its outcome refused. No `phx-debounce` is drawn: each change event the browser sends
  asks the host once. A `re_present` that is not a function of two
  arguments raises `ArgumentError` when the component mounts, as the host's
  wiring.

  The host's function answers as its `present/1` would, or its `present/2`
  where it exports one, for where the Journey is with the draft's responses
  beside the ones already given, without keeping them:

      def re_present(journey, %{"responses" => draft}) do
        with {:ok, execution} <- Library.Executions.fetch(journey),
             root = Library.Executions.with_responses(execution, draft),
             {:ok, answer} <-
               Riddler.Journey.present(execution.document, execution.status, root) do
          {:ok, answer}
        else
          _missing -> {:error, :no_such_journey}
        end
      end

  ## What the component holds

  The Journey's name, the host's modules and options, the answer drawn, the
  Journey's scope, the findings of the last refusal, a count of refusals and
  the reference of the pending retry timer, if a waiting answer set one:
  nothing a visitor typed, except that a re-presented answer carries the
  draft's values in its questions, a secret question's never, until the
  next answer replaces it. What a submit carries is handed to the
  host and not kept, so a secret question's value is in no assign after the
  submit and in no markup. The component logs nothing but the line a
  callback outside its contract earns, and the secret
  question's input is named under `"riddler-password"`, which Phoenix's
  default `:filter_parameters` filters out of the line LiveView logs for
  each event; a host that changes that setting keeps a filter that
  matches `password`.
  """

  use Phoenix.LiveComponent

  require Logger

  alias Phoenix.HTML.Safe
  alias Phoenix.LiveView.Socket
  alias Riddler.Journey
  alias Riddler.Journey.Access
  alias RiddlerLiveView.Components
  alias RiddlerLiveView.LocalTime

  @options [
    :id,
    :journey,
    :host,
    :access,
    :actor,
    :components,
    :finding_text,
    :unknown_text,
    :time_zone,
    :waiting_text,
    :done_text,
    :refused_text,
    :id_prefix,
    :class,
    :re_present,
    :sets
  ]

  @defaults %{
    access: nil,
    actor: nil,
    components: %{},
    finding_text: %{},
    unknown_text: nil,
    time_zone: nil,
    waiting_text: "One moment.",
    done_text: "All done.",
    refused_text: "There is nothing to show here.",
    id_prefix: nil,
    class: nil,
    re_present: nil,
    sets: []
  }

  # The sets of element types the package draws, which it names to the host
  # on every present and re-present, before the names of the host's own sets.
  @supports ["riddler.screens/1", "riddler.screens/2"]

  @question_types ~w(text_question secret_question choice_question boolean_question)

  # The kinds that hold elements of their own; a question or a button inside
  # one is the screen's as much as one on the screen's own list.
  @containers ~w(group row)

  # A change to any of these draws the Journey afresh, through the host's
  # present/1 and the access check, as on mount.
  @presenting [:journey, :host, :access, :actor]

  # The component's own ceiling on a retry timer, about 49.7 days: a longer
  # retry_after_ms waits this long.
  @retry_ceiling_ms 4_294_967_295

  @impl true
  @spec mount(Socket.t()) :: {:ok, Socket.t()}
  def mount(socket) do
    {:ok,
     assign(socket,
       answer: nil,
       scope: nil,
       refused: false,
       findings: [],
       refusals: 0,
       retry: nil
     )}
  end

  @impl true
  @spec update(map(), Socket.t()) :: {:ok, Socket.t()}
  def update(assigns, socket) do
    first = not Map.has_key?(socket.assigns, :journey)
    changed = Enum.any?(@presenting, &changed?(assigns, socket.assigns, &1))

    socket =
      socket
      |> assign(if first, do: @defaults, else: %{})
      |> assign(Map.take(assigns, @options))

    check_wiring!(socket.assigns)

    if first or changed or Map.get(assigns, :refresh) == true,
      do: {:ok, present(socket)},
      else: {:ok, socket}
  end

  defp changed?(assigns, held, key),
    do: Map.has_key?(assigns, key) and Map.get(assigns, key) != Map.get(held, key)

  @impl true
  @spec handle_event(String.t(), map(), Socket.t()) :: {:noreply, Socket.t()}
  def handle_event("submit", params, socket) do
    with {:ok, screen, moves} <- presented_screen(socket),
         :ok <- same_screen(params["riddler-screen"], screen),
         [] <- Components.unknown_kinds(screen, socket.assigns.components),
         {:ok, _button} <- pressed_button(screen, moves, params["outcome"]),
         submit = %{
           "screen" => screen["key"],
           "outcome" => params["outcome"],
           "responses" => responses(screen, socket.assigns, params)
         },
         {:ok, submit} <- Journey.decode_submit(submit),
         {:access, :ok} <- {:access, authorize(socket, :submit)} do
      %{host: host, journey: journey} = socket.assigns

      "the host's submit/2"
      |> guarded(fn -> host.submit(journey, submit) end)
      |> step("the host's submit/2", socket)
    else
      {:access, :refused} -> {:noreply, refuse(socket)}
      _refused -> {:noreply, socket}
    end
  end

  def handle_event("change", params, socket) do
    with re_present when is_function(re_present, 2) <- socket.assigns.re_present,
         {:ok, screen, _moves} <- presented_screen(socket),
         :ok <- same_screen(params["riddler-screen"], screen),
         {:access, :ok} <- {:access, authorize(socket, :present)} do
      %{journey: journey} = socket.assigns

      draft =
        socket.assigns
        |> sets_opts()
        |> Map.merge(%{
          "screen" => screen["key"],
          "responses" => draft(screen, socket.assigns, params)
        })

      "the host's re_present"
      |> guarded(fn -> re_present.(journey, draft) end)
      |> redraw(screen, draft, socket)
    else
      {:access, :refused} -> {:noreply, refuse(socket)}
      _refused -> {:noreply, socket}
    end
  end

  def handle_event("back", params, socket) do
    with {:ok, screen, moves} <- presented_screen(socket),
         {:ok, %{"back" => true} = request} <- Journey.decode_submit(params),
         :ok <- same_screen(request["screen"], screen),
         true <- moves["back"] == true,
         {:access, :ok} <- {:access, authorize(socket, :back)} do
      %{host: host, journey: journey} = socket.assigns

      "the host's back/2"
      |> guarded(fn -> host.back(journey, request) end)
      |> step("the host's back/2", socket)
    else
      {:access, :refused} -> {:noreply, refuse(socket)}
      _refused -> {:noreply, socket}
    end
  end

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    assigns =
      assign(assigns,
        state: assigns.answer && assigns.answer["state"],
        change: if(assigns[:re_present], do: "change")
      )

    ~H"""
    <div
      id={@id}
      class={["riddler-journey" | List.wrap(@class)]}
      data-riddler-journey
      data-riddler-state={@state}
    >
      <form
        :if={@state == "screen"}
        phx-submit="submit"
        phx-change={@change}
        phx-target={@myself}
        phx-value-riddler-screen={@answer["screen"]["key"]}
        class="riddler-form"
      >
        <Components.frame
          screen={@answer["screen"]}
          progress={@answer["progress"]}
          findings={@findings}
          finding_text={@finding_text}
          refusals={@refusals}
          components={@components}
          id_prefix={@id_prefix || @id}
        >
          <Components.elements
            screen={@answer["screen"]}
            moves={@answer["moves"]}
            components={@components}
            findings={@findings}
            finding_text={@finding_text}
            unknown_text={@unknown_text}
            time_zone={@time_zone}
            id_prefix={@id_prefix || @id}
          />
        </Components.frame>
        <Components.back screen={@answer["screen"]} moves={@answer["moves"]} target={@myself} />
      </form>
      <p
        :if={@state == "waiting"}
        role="status"
        class="riddler-waiting"
        data-riddler-waiting
        data-riddler-reason={@answer["reason"]}
      >
        {@waiting_text}
      </p>
      <p :if={@state == "done"} class="riddler-done" data-riddler-done>{@done_text}</p>
      <p :if={@refused} class="riddler-refused" data-riddler-refused>{@refused_text}</p>
    </div>
    """
  end

  # A host that leaves out the Journey, its host module or its access module
  # has wired the component wrongly; no visitor's input reaches this, so it
  # raises rather than drawing the visitor's refusal.
  defp check_wiring!(assigns) do
    for key <- [:journey, :host], is_nil(assigns[key]) do
      raise ArgumentError, "RiddlerLiveView.Journey needs the #{inspect(key)} assign"
    end

    if not (is_nil(assigns[:re_present]) or is_function(assigns[:re_present], 2)) do
      raise ArgumentError,
            "RiddlerLiveView.Journey needs the :re_present assign to be nil " <>
              "or a function of two arguments"
    end

    if not set_modules?(assigns[:sets]) do
      raise ArgumentError,
            "RiddlerLiveView.Journey needs the :sets assign to be a list of " <>
              "modules implementing Riddler.Screens.TypeSet"
    end

    if not access_module?(assigns[:access]) do
      raise ArgumentError,
            "RiddlerLiveView.Journey needs the :access assign, " <>
              "a module implementing Riddler.Journey.Access"
    end

    :ok
  end

  defp access_module?(access) when is_atom(access) and not is_nil(access),
    do: Code.ensure_loaded?(access) and function_exported?(access, :member?, 2)

  defp access_module?(_access), do: false

  defp set_modules?(sets) when is_list(sets) do
    Enum.all?(sets, fn set ->
      is_atom(set) and not is_nil(set) and Code.ensure_loaded?(set) and
        function_exported?(set, :name, 0)
    end)
  end

  defp set_modules?(_sets), do: false

  # Asks the host where the Journey is, asks the access module whether the
  # actor may see it, and draws the answer or the refusal.
  defp present(socket) do
    {callback, presented} = ask_present(socket)

    case presented do
      {:ok, scope, answer} when is_map(answer) ->
        socket = assign(socket, scope: scope)

        with :ok <- authorize(socket, :present),
             {:ok, answer} <- fitted(callback, socket, answer),
             :ok <- drawable(callback, socket, shown(answer)) do
          show(socket, answer)
        else
          _refused -> refuse(socket)
        end

      {:error, :no_such_journey} ->
        refuse(socket)

      answer ->
        outside(callback, answer)
        refuse(socket)
    end
  end

  # Where the Journey is, from the host's present/2 with the sets the
  # package names where the host exports it, else from its present/1, whose
  # answer `fitted/3` fits. Answers the callback asked beside its answer.
  defp ask_present(socket) do
    %{host: host, journey: journey} = socket.assigns

    if present_2?(host) do
      opts = sets_opts(socket.assigns)

      {"the host's present/2",
       guarded("the host's present/2", fn -> host.present(journey, opts) end)}
    else
      {"the host's present/1", guarded("the host's present/1", fn -> host.present(journey) end)}
    end
  end

  defp present_2?(host),
    do: is_atom(host) and Code.ensure_loaded?(host) and function_exported?(host, :present, 2)

  # The options a host's present/2 is handed, and the draft of a re-present
  # carries: the names of the package's sets, then those of the host's own.
  defp sets_opts(assigns), do: %{"supports" => supports(assigns)}

  defp supports(%{sets: sets}), do: @supports ++ Enum.map(sets, & &1.name())

  # An answer fitted to the sets the package names, where the host does not
  # export present/2 and so did not fit it: `Riddler.Journey.fit/2`, which
  # knows riddler's own sets alone, so an element of a host's kind in it is
  # the unsupported_elements refusal. An answer of no shape riddler presents
  # is left for the shape check to refuse.
  defp fitted(callback, socket, answer) do
    if present_2?(socket.assigns.host) or not shaped?(answer),
      do: {:ok, answer},
      else: fit(callback, socket, answer)
  end

  defp fit(callback, socket, answer) do
    case guarded(callback, fn -> Journey.fit(answer, sets_opts(socket.assigns)) end) do
      {:ok, fitted} ->
        {:ok, fitted}

      refused ->
        outside(callback, refused)
        :outside
    end
  end

  # The access check, asked before each host callback that shows or steps
  # the Journey: `:present` when the answer is fetched, `:submit` before
  # `submit/2` and `:back` before `back/2`. Anything but `:ok` refuses.
  defp authorize(socket, operation) do
    %{access: access, actor: actor, scope: scope} = socket.assigns

    case guarded("the access check", fn -> Access.check(access, actor, scope, operation) end) do
      :ok -> :ok
      _refused -> :refused
    end
  end

  # Where the Journey is after a submit or a back: the host's present/2
  # asked again where the host exports it, so the answer drawn is fitted to
  # the sets the package names; else the callback's own answer, fitted.
  defp step({:ok, answer}, callback, socket) when is_map(answer) do
    if present_2?(socket.assigns.host),
      do: re_read(socket),
      else: draw_step(fitted(callback, socket, answer), callback, socket)
  end

  defp step({:error, :no_such_journey}, _callback, socket), do: {:noreply, refuse(socket)}

  defp step({:error, findings} = answer, callback, socket) when is_list(findings) do
    with true <- Enum.all?(findings, &is_map/1),
         drawn = [findings: findings, refusals: socket.assigns.refusals + 1],
         :ok <- drawable(callback, socket, drawn) do
      {:noreply, assign(socket, drawn)}
    else
      false -> keep(answer, callback, socket)
      :outside -> {:noreply, socket}
    end
  end

  defp step(answer, callback, socket), do: keep(answer, callback, socket)

  defp draw_step({:ok, answer}, callback, socket) do
    case drawable(callback, socket, shown(answer)) do
      :ok -> {:noreply, show(socket, answer)}
      :outside -> {:noreply, socket}
    end
  end

  defp draw_step(:outside, _callback, socket), do: {:noreply, socket}

  # The host's present/2, asked after a step for the answer to draw. The
  # scope stays the one held: a scope does not change once a Journey starts.
  defp re_read(socket) do
    %{host: host, journey: journey} = socket.assigns
    opts = sets_opts(socket.assigns)
    callback = "the host's present/2"

    case guarded(callback, fn -> host.present(journey, opts) end) do
      {:ok, _scope, answer} when is_map(answer) -> draw_step({:ok, answer}, callback, socket)
      {:error, :no_such_journey} -> {:noreply, refuse(socket)}
      answer -> keep(answer, callback, socket)
    end
  end

  # What a re-present draws: a screen answer with the key of the screen
  # drawn, with the draft's values in its questions. A re-present steps
  # nothing, so any other state, or a screen of another key, is outside the
  # hook's contract and keeps what is drawn.
  #
  # Where the host does not export present/2, the answer is fitted first, as
  # present/1's is, and the unsupported_elements refusal fitting can give is
  # drawn as the waiting answer it is; so is that refusal where the host's
  # own function answers it.
  defp redraw({:ok, answer}, screen, draft, socket) when is_map(answer) do
    case fitted("the host's re_present", socket, answer) do
      {:ok, fitted} -> redraw_fitted(fitted, screen, draft, socket)
      :outside -> {:noreply, socket}
    end
  end

  defp redraw({:error, :no_such_journey}, _screen, _draft, socket),
    do: {:noreply, refuse(socket)}

  defp redraw(answer, _screen, _draft, socket),
    do: keep(answer, "the host's re_present", socket)

  defp redraw_fitted(
         %{"state" => "screen", "screen" => %{"key" => key}} = answer,
         %{"key" => key},
         draft,
         socket
       ) do
    draw_step({:ok, with_draft(answer, draft["responses"])}, "the host's re_present", socket)
  end

  defp redraw_fitted(
         %{"state" => "waiting", "reason" => "unsupported_elements"} = answer,
         _screen,
         _draft,
         socket
       ),
       do: draw_step({:ok, answer}, "the host's re_present", socket)

  defp redraw_fitted(answer, _screen, _draft, socket),
    do: keep({:ok, answer}, "the host's re_present", socket)

  # The visitor's typed values, drawn in the re-presented screen's
  # questions, so that drawing the form again loses none of them. An answer
  # whose elements are not a list is left as it is, for the shape check.
  defp with_draft(%{"screen" => %{"elements" => elements}} = answer, responses)
       when is_list(elements) do
    put_in(answer, ["screen", "elements"], with_values(elements, responses))
  end

  defp with_draft(answer, _responses), do: answer

  defp with_values(elements, responses) do
    Enum.map(elements, fn
      %{"type" => "secret_question"} = element ->
        element

      %{"type" => type, "elements" => children} = element
      when type in @containers and is_list(children) ->
        Map.put(element, "elements", with_values(children, responses))

      %{"key" => key} = element when is_map_key(responses, key) ->
        Map.put(element, "value", Map.fetch!(responses, key))

      element ->
        element
    end)
  end

  # The responses a submit of the screen drawn would carry, with every
  # secret question left out: a draft never carries a secret to the host.
  defp draft(screen, assigns, params) do
    secrets =
      for %{"type" => "secret_question", "key" => key} <- leaves(screen["elements"]),
          do: key

    screen |> responses(assigns, params) |> Map.drop(secrets)
  end

  # An answer outside the host's contract keeps what is drawn. One the
  # shape check or the render probe refused is logged there, and kept the
  # same way.
  defp keep(answer, callback, socket) do
    outside(callback, answer)
    {:noreply, socket}
  end

  # Whether the component can draw what the host answered: the answer is
  # of a shape riddler presents, and the markup renders. The render is
  # probed here, inside the guard, because a component that raises on a
  # field it reads would otherwise crash the LiveView while it renders,
  # with the event's parameters in the crash report. A refusal is logged as
  # an answer outside the contract.
  defp drawable(callback, socket, changes) do
    candidate = assign(socket, changes)

    with true <- shaped?(candidate.assigns.answer),
         :ok <- guarded(callback, fn -> probe(candidate.assigns) end) do
      :ok
    else
      false ->
        outside(callback, :misshapen)
        :outside

      _logged ->
        :outside
    end
  end

  defp probe(assigns) do
    assigns
    |> Map.put(:__changed__, nil)
    |> render()
    |> Safe.to_iodata()

    :ok
  end

  defp shaped?(%{"state" => "screen", "screen" => %{} = screen, "moves" => %{}} = answer),
    do:
      is_binary(screen["key"]) and shaped_elements?(screen["elements"]) and
        (is_nil(answer["progress"]) or is_map(answer["progress"]))

  defp shaped?(%{"state" => "waiting"} = answer) do
    case Map.fetch(answer, "retry_after_ms") do
      {:ok, ms} -> is_integer(ms) and ms >= 0
      :error -> true
    end
  end

  defp shaped?(%{"state" => "done"}), do: true
  defp shaped?(_answer), do: false

  # A list of maps, and a group's or a row's elements a list of maps too.
  defp shaped_elements?(elements) when is_list(elements) do
    Enum.all?(elements, fn
      %{"type" => type} = element when type in @containers ->
        shaped_elements?(element["elements"])

      element ->
        is_map(element)
    end)
  end

  defp shaped_elements?(_elements), do: false

  # Calls a host's callback so that a raise, a throw or an exit does not
  # crash the LiveView, whose crash report would carry the event's
  # parameters. The one log line names the callback and the kind of failure,
  # never the exception's message, which may carry what the host was handed.
  defp guarded(callback, fun) do
    fun.()
  rescue
    exception -> failed(callback, "raised #{inspect(exception.__struct__)}")
  catch
    :throw, _value -> failed(callback, "threw")
    :exit, _reason -> failed(callback, "exited")
  end

  defp failed(callback, how) do
    Logger.error("RiddlerLiveView.Journey: #{callback} #{how}")
    {:outside, callback}
  end

  # A failure `guarded/2` already logged is not logged twice.
  defp outside(_callback, {:outside, _logged}), do: :ok

  defp outside(callback, _answer) do
    Logger.error("RiddlerLiveView.Journey: #{callback} answered outside its contract")
  end

  # What drawing an answer assigns, besides its retry timer: the probe
  # renders exactly these before show/2 draws them.
  defp shown(answer), do: [answer: answer, refused: false, findings: []]

  defp show(socket, answer) do
    socket |> assign(shown(answer)) |> assign(retry: retry(socket, answer))
  end

  defp refuse(socket),
    do: assign(socket, answer: nil, refused: true, findings: [], retry: retry(socket, nil))

  # One timer at a time: whatever answer is drawn next, a pending retry is
  # cancelled first, and a new one is set only for a waiting answer that
  # carries a hint, and only on a connected socket.
  defp retry(socket, answer) do
    if socket.assigns.retry, do: Process.cancel_timer(socket.assigns.retry)

    case answer do
      %{"state" => "waiting", "retry_after_ms" => ms} when is_integer(ms) ->
        if connected?(socket),
          do:
            send_update_after(
              self(),
              __MODULE__,
              %{id: socket.assigns.id, refresh: true},
              min(ms, @retry_ceiling_ms)
            )

      _answer ->
        nil
    end
  end

  defp presented_screen(%{assigns: %{answer: %{"state" => "screen"} = answer}}),
    do: {:ok, answer["screen"], answer["moves"]}

  defp presented_screen(_socket), do: :error

  defp same_screen(key, %{"key" => key}) when is_binary(key), do: :ok
  defp same_screen(_key, _screen), do: :error

  # The button presented on the screen that raises the outcome, where the
  # moves list that outcome.
  defp pressed_button(screen, moves, outcome) when is_binary(outcome) do
    with true <- outcome in List.wrap(moves["outcomes"]),
         %{} = button <-
           Enum.find(
             leaves(screen["elements"]),
             &(&1["type"] == "button" and &1["outcome"] == outcome)
           ) do
      {:ok, button}
    else
      _ -> :error
    end
  end

  defp pressed_button(_screen, _moves, _outcome), do: :error

  # One response per question presented on the screen, read from the form
  # by the question's key; nothing else the form carries is handed on.
  defp responses(screen, assigns, params) do
    zone = LocalTime.zone(assigns.time_zone)

    screen["elements"]
    |> leaves()
    |> Enum.flat_map(fn element -> response(element, assigns.components, params) end)
    |> Enum.map(fn {key, value} -> {key, with_offset(screen, key, value, zone)} end)
    |> Map.new()
  end

  # A datetime question drawn as a datetime-local input submits a wall time;
  # riddler validates an instant, so the visitor's offset is added to it.
  defp with_offset(_screen, _key, value, nil), do: value

  defp with_offset(screen, key, value, zone) do
    if Enum.any?(
         leaves(screen["elements"]),
         &match?(%{"type" => "text_question", "key" => ^key, "format" => "datetime"}, &1)
       ),
       do: LocalTime.instant(value, zone),
       else: value
  end

  defp response(%{"type" => type, "key" => key} = element, _components, params)
       when type in @question_types and is_binary(key) do
    case {type, fetch_response(type, params, key)} do
      {"boolean_question", {:ok, "true"}} -> [{key, true}]
      {"boolean_question", :error} -> [{key, false}]
      {"choice_question", :error} -> if element["select"] == "many", do: [{key, []}], else: []
      {"secret_question", {:ok, ""}} -> []
      {_type, {:ok, value}} -> [{key, value}]
      {_type, :error} -> []
    end
  end

  # An element of a host's own kind answers what the form carries under its
  # key, as the host's component drew it.
  defp response(%{"type" => type, "key" => key}, components, params)
       when is_binary(type) and is_binary(key) and is_map_key(components, type) do
    case Map.fetch(params, key) do
      {:ok, value} -> [{key, value}]
      :error -> []
    end
  end

  defp response(_element, _components, _params), do: []

  # A secret question's input is named under "riddler-password", so the
  # value is read from there; every other question's from its own key.
  defp fetch_response("secret_question", params, key) do
    case params do
      %{"riddler-password" => %{} = secrets} -> Map.fetch(secrets, key)
      _params -> :error
    end
  end

  defp fetch_response(_type, params, key), do: Map.fetch(params, key)

  # Every element of the screen that is not a group or a row, in the order
  # the answer gives them: a container's elements where the container
  # stands, so a question or a button inside one is read as any other.
  defp leaves(elements) do
    Enum.flat_map(List.wrap(elements), fn
      %{"type" => type, "elements" => children} when type in @containers and is_list(children) ->
        leaves(children)

      %{"type" => type} when type in @containers ->
        []

      element ->
        [element]
    end)
  end
end

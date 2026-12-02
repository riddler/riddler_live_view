defmodule RiddlerLiveView.AccessibilityTest do
  @moduledoc """
  Deterministic accessibility rules over the HTML the components render.

  Each rule is a function from rendered markup to a list of violations; an
  empty list passes. Every rule runs over every case of every component, so
  a component that breaks a rule fails the gate. A component joins by adding
  its cases to `cases/0`; a rule joins by adding a clause to `rules/0`, its
  name to `@rule_names` and its bad markup to the rules' own test.
  """

  use ExUnit.Case, async: true

  import Phoenix.Component
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  alias RiddlerLiveView.Components

  @screen %{"key" => "details", "title" => "Patron registration", "elements" => []}

  defp cases do
    [
      {"frame with title", frame(@screen, nil)},
      {"frame with title and progress", frame(@screen, %{"step" => 1, "of" => 3})},
      {"frame without title, with progress",
       frame(%{@screen | "title" => nil}, %{"step" => 3, "of" => 3})},
      {"heading level 1", heading(1, "Patron registration")},
      {"heading level 4", heading(4, "Your library card")},
      {"heading with blank text", heading(2, " ")},
      {"text", text("Bring a proof of address to the branch.")},
      {"text, caption", text("Bring a proof of address to the branch.", "caption")},
      {"image", image(%{})},
      {"image, decorative, with size and fit",
       image(%{"alt" => "", "size" => "banner", "fit" => "contain"})},
      {"image, a data: image", image(%{"src" => "data:image/png;base64,iVBORw0KGgo="})},
      {"divider", divider()},
      {"link", link_html(%{})},
      {"link, host-relative, styled as a button",
       link_html(%{"href" => "/branches/riverside", "style" => "button"})},
      {"frame around an image, a divider, a link and a button", displayed()},
      {"frame around a level 1 heading and a text", composed()},
      {"text question", text_question(%{})},
      {"text question, required, with help and a value",
       text_question(%{
         "required" => true,
         "help" => "One reminder a week.",
         "value" => "ada@example.org"
       })},
      {"text question, phone format", text_question(%{"format" => "phone", "key" => "phone"})},
      {"text question, date format with bounds",
       text_question(%{"format" => "date", "min" => "1900-01-01", "max" => "2026-11-26"})},
      {"text question, time format with seconds",
       text_question(%{"format" => "time", "value" => "10:15:30"})},
      {"text question, datetime format", text_question(%{"format" => "datetime"})},
      {"text question, datetime format in the visitor's zone, required, with bounds and a finding",
       datetime_question(
         %{
           "required" => true,
           "help" => "Any time the branch is open.",
           "min" => "2026-11-27T16:00Z",
           "max" => "2026-11-28T01:00Z",
           "value" => "2026-11-27T18:30:00Z"
         },
         [finding("response.out_of_range", "pickup_at")]
       )},
      {"text question, multiline, required, with help",
       text_question(%{
         "format" => nil,
         "style" => "multiline",
         "required" => true,
         "help" => "Optional."
       })},
      {"text question, slider",
       text_question(%{"format" => "integer", "style" => "slider", "min" => 1, "max" => 10})},
      {"text question, stepper, with a finding",
       text_question(%{"format" => "number", "style" => "stepper"}, [
         finding("response.out_of_range", "reminder_email")
       ])},
      {"secret question", secret_question(%{})},
      {"secret question, held", secret_question(%{"held" => true})},
      {"secret question, required, held, with help",
       secret_question(%{"held" => true, "required" => true, "help" => "Four digits."})},
      {"frame around a text question and a secret question", questions()},
      {"choice question, one", choice_question(%{})},
      {"choice question, one, required, with help and a value",
       choice_question(%{
         "required" => true,
         "help" => "Change it at the desk.",
         "value" => "child"
       })},
      {"choice question, one, dropdown",
       choice_question(%{"style" => "dropdown", "value" => "adult"})},
      {"choice question, many, with bounds and values",
       choice_question(%{
         "select" => "many",
         "min_selections" => 1,
         "max_selections" => 2,
         "value" => ["adult", "child"]
       })},
      {"choice question, many, list, with help",
       choice_question(%{"select" => "many", "style" => "list", "help" => "Pick any."})},
      {"choice question, one, chips, with option descriptions",
       choice_question(%{"style" => "chips", "answer_options" => described_options()})},
      {"choice question, many, chips",
       choice_question(%{"select" => "many", "style" => "chips"})},
      {"choice question, one, dropdown, with option descriptions and a finding",
       choice_question(%{"style" => "dropdown", "answer_options" => described_options()}, [
         finding("response.required", "card_type")
       ])},
      {"choice question, one, searchable, with option descriptions and a finding",
       choice_question(%{"searchable" => true, "answer_options" => described_options()}, [
         finding("response.not_an_option", "card_type")
       ])},
      {"choice question, many, searchable",
       choice_question(%{"select" => "many", "searchable" => true})},
      {"boolean question", boolean_question(%{})},
      {"boolean question, required, ticked, with help",
       boolean_question(%{"required" => true, "value" => true, "help" => "Twelve items."})},
      {"frame around a choice question and a boolean question", choices()},
      {"button", button(%{})},
      {"button that does not validate, with a style",
       button(%{"validates" => false, "style" => "secondary"})},
      {"back", back()},
      {"frame around a question, two buttons and back", moves()},
      {"text question with an author's finding and help",
       text_question(%{"help" => "Weekly."}, [
         finding("response.format", "reminder_email", "Check the address.")
       ])},
      {"secret question, held, with two findings and help",
       secret_question(%{"held" => true, "help" => "Four digits."}, [
         finding("response.required", "card_pin"),
         finding("response.invalid_shape", "card_pin")
       ])},
      {"choice question, one, with a finding",
       choice_question(%{"help" => "Ask."}, [finding("response.required", "card_type")])},
      {"choice question, many, list, with a finding",
       choice_question(%{"select" => "many", "style" => "list"}, [
         finding("response.out_of_range", "card_type")
       ])},
      {"boolean question with a finding",
       boolean_question(%{}, [finding("response.required", "agrees_to_rules")])},
      {"text question with another question's finding",
       text_question(%{}, [finding("response.required", "card_pin")])},
      {"frame around questions with their findings and the screen's own", refused(true)},
      {"frame around questions with their findings only", refused(false)},
      {"elements of the kinds the package draws", drawn_elements([])},
      {"elements with a kind nothing draws", drawn_elements([%{"type" => "rating_question"}])},
      {"elements with a host's own kind", hosted_elements()},
      {"every kind with an accessible label and description", accessible_elements()},
      {"choice question, one, dropdown, with an accessible label, help and a finding",
       choice_question(
         %{
           "style" => "dropdown",
           "help" => "Ask.",
           "accessible_label" => "Card type",
           "accessible_description" => "Adult or child."
         },
         [finding("response.required", "card_type")]
       )},
      {"choice question, one, searchable, with an accessible label",
       choice_question(%{"searchable" => true, "accessible_label" => "Card type"})},
      {"text question, multiline, with an accessible label, a finding and help",
       text_question(
         %{
           "format" => nil,
           "style" => "multiline",
           "help" => "Optional.",
           "accessible_label" => "Notes for the desk",
           "accessible_description" => "Read by staff only."
         },
         [finding("response.required", "reminder_email")]
       )},
      {"blocked button with an accessible description",
       drawn_elements([
         %{"type" => "rating_question"},
         %{
           "type" => "button",
           "key" => "details_later",
           "label" => "Later",
           "outcome" => "details_submitted",
           "accessible_label" => "Finish the details later",
           "accessible_description" => "Keeps what you entered."
         }
       ])},
      {"a titled card group holding a row of weighted questions, and an untitled group",
       tree(%{})},
      {"a tree with accessible labels and descriptions on its groups and its row",
       tree(%{
         "accessible_label" => "Your name as printed",
         "accessible_description" => "It appears on the card."
       })},
      {"a tree with a finding on a question inside a row and a kind nothing draws",
       tree(%{}, findings: [finding("response.required", "family_name")], unknown: true)},
      {"journey on a screen with findings and back", journey(:screen)},
      {"journey waiting", journey(:waiting)},
      {"journey done", journey(:done)},
      {"journey refused", journey(:refused)}
    ]
  end

  defp rules do
    [
      {"no inline style and no style element", &no_style/1},
      {"every component carries a class", &component_has_class/1},
      {"no empty heading", &no_empty_heading/1},
      {"aria-labelledby names an id in the markup", &labelledby_resolves/1},
      {"no duplicate id", &ids_unique/1},
      {"a progress bar has a name, a max and a value within it", &progress_named_and_bounded/1},
      {"every input has a label naming it", &input_labelled/1},
      {"aria-describedby names ids in the markup", &describedby_resolves/1},
      {"every fieldset opens on a legend with text", &fieldset_has_legend/1},
      {"every select is named by a label or by text it is labelled by", &select_named/1},
      {"every button has text", &button_has_text/1},
      {"every button says its type", &button_typed/1},
      {"aria-invalid only on a form control that names a finding", &invalid_names_finding/1},
      {"focus moves only to a finding in the markup that can take it", &focus_reaches_finding/1},
      {"a disabled button names text that says why", &disabled_button_says_why/1},
      {"every image carries an alt attribute", &image_has_alt/1},
      {"every link has an href and text", &link_has_href_and_text/1},
      {"a link submits nothing and raises no outcome", &link_submits_nothing/1},
      {"a divider is an hr that keeps its separator role", &divider_is_separator/1},
      {"every option description is named by its option", &option_description_named/1},
      {"a list attribute names a datalist in the markup", &list_names_datalist/1},
      {"a slider carries a min and a max", &slider_bounded/1},
      {"an aria-label is not blank and sits on a node that takes a name",
       &aria_label_on_named_node/1},
      {"an accessible description is hidden text named last by its element",
       &accessible_description_named/1},
      {"a control named by aria-label is not also aria-labelledby", &label_not_overridden/1},
      {"radios and checkboxes sharing a name sit in a fieldset with a legend", &choice_grouped/1},
      {"a finding drawn for a question marks its controls invalid and names it",
       &finding_marks_controls/1},
      {"no positive tabindex", &no_positive_tabindex/1},
      {"nothing focusable is hidden", &nothing_focusable_hidden/1},
      {"the controls of one element are next to each other in focus order",
       &focus_keeps_element_together/1},
      {"a group is a fieldset or a div, and a row is a div, each with no role",
       &containers_drawn_plainly/1},
      {"a weight is drawn only on an element of a row", &weight_on_row_element/1}
    ]
  end

  @rule_names [
    "no inline style and no style element",
    "every component carries a class",
    "no empty heading",
    "aria-labelledby names an id in the markup",
    "no duplicate id",
    "a progress bar has a name, a max and a value within it",
    "every input has a label naming it",
    "aria-describedby names ids in the markup",
    "every fieldset opens on a legend with text",
    "every select is named by a label or by text it is labelled by",
    "every button has text",
    "every button says its type",
    "aria-invalid only on a form control that names a finding",
    "focus moves only to a finding in the markup that can take it",
    "a disabled button names text that says why",
    "every image carries an alt attribute",
    "every link has an href and text",
    "a link submits nothing and raises no outcome",
    "a divider is an hr that keeps its separator role",
    "every option description is named by its option",
    "a list attribute names a datalist in the markup",
    "a slider carries a min and a max",
    "an aria-label is not blank and sits on a node that takes a name",
    "an accessible description is hidden text named last by its element",
    "a control named by aria-label is not also aria-labelledby",
    "radios and checkboxes sharing a name sit in a fieldset with a legend",
    "a finding drawn for a question marks its controls invalid and names it",
    "no positive tabindex",
    "nothing focusable is hidden",
    "the controls of one element are next to each other in focus order",
    "a group is a fieldset or a div, and a row is a div, each with no role",
    "a weight is drawn only on an element of a row"
  ]

  for name <- @rule_names do
    # Mutation: per rule, the matching sabotage named on the rule's function below.
    test "accessibility rule holds over every component case: #{name}" do
      {name, check} = List.keyfind(rules(), unquote(name), 0)

      for {label, html} <- cases() do
        assert check.(html) == [], "#{name} fails on #{label}:\n#{html}"
      end
    end
  end

  test "every rule runs as a test of its own" do
    assert Enum.map(rules(), &elem(&1, 0)) == @rule_names
  end

  # Focus order, deterministically: no positive tabindex (a rule above), so a
  # Tab press follows the document; the document draws each element's
  # controls together; and the elements come in the screen's order. A
  # control outside every element, the Back control, comes last.
  # Mutation: draw the screen's elements in reverse in elements/1.
  test "a Tab press reaches the elements' controls in the screen's order" do
    assert collapsed_focus_order(drawn_elements([])) ==
             ~w(reminder_email card_pin card_type agrees_to_rules details_continue)

    assert collapsed_focus_order(accessible_elements()) ==
             ~w(lending_rules reminder_email card_pin card_type agrees_to_rules details_continue) ++
               [nil]

    assert collapsed_focus_order(displayed()) == ["lending_rules", "details_continue", nil]
    assert collapsed_focus_order(hosted_elements()) == ["details_continue"]

    # A blocked button is disabled, so a Tab press skips it.
    assert collapsed_focus_order(drawn_elements([%{"type" => "rating_question"}])) ==
             ~w(reminder_email card_pin card_type agrees_to_rules)

    # A tree is read in the answer's order: a group's and a row's controls
    # where the group or the row stands, the button after them.
    assert collapsed_focus_order(tree(%{})) ==
             ~w(given_name family_name guardian_name agrees_to_rules name_next)

    assert collapsed_focus_order(journey(:screen)) ==
             ~w(reminder_email card_pin details_continue) ++ [nil]
  end

  # The rules over findings and focus read the markup through tags/1; this
  # proves they find what they look for in the cases, so a pass is not an
  # empty scan.
  test "the finding and focus rules reach the markup they check" do
    owned_findings =
      for {_label, html} <- cases(),
          {"p", attrs, ancestors} <- tags(html),
          attrs =~ ~r/\sdata-riddler-finding="/,
          owner_key([attrs | Enum.map(ancestors, &elem(&1, 1))]) != nil,
          do: attrs

    assert length(owned_findings) >= 10

    owned_controls =
      for {_label, html} <- cases(),
          {tag, attrs, ancestors} <- tags(html),
          control?(tag, attrs),
          do: {owner_key([attrs | Enum.map(ancestors, &elem(&1, 1))]), tag}

    assert {"card_type", "input"} in owned_controls
    assert {"card_type", "select"} in owned_controls
    assert {"reminder_email", "input"} in owned_controls

    shared_names =
      for {_label, html} <- cases(),
          {name, count} <- html |> choice_names() |> Enum.frequencies(),
          count > 1,
          do: name

    assert "card_type" in shared_names
    assert "card_type[]" in shared_names

    weighted =
      for {_label, html} <- cases(),
          {_tag, attrs, [{"div", parent} | _]} <- tags(html),
          attrs =~ ~r/\sdata-riddler-weight="/,
          parent =~ ~s( data-riddler-element="row"),
          do: attrs

    assert length(weighted) >= 2

    containers =
      for {_label, html} <- cases(),
          {tag, attrs, _ancestors} <- tags(html),
          attrs =~ ~r/\sdata-riddler-element="(?:group|row)"/,
          uniq: true,
          do: tag

    assert Enum.sort(containers) == ~w(div fieldset)
  end

  # The rules themselves are tested: each one reports the defect it names.
  test "every rule reports the markup it exists to refuse" do
    bad = %{
      "no inline style and no style element" => [
        ~s(<p class="a" style="color: red">x</p>),
        ~s(<style>p {}</style>)
      ],
      "every component carries a class" => [
        ~s(<p data-riddler-element="text">x</p>),
        ~s(<section class="" data-riddler-screen="s">x</section>),
        ~s(<legend data-riddler-legend>x</legend>),
        ~s(<option data-riddler-option="a"></option>),
        ~s(<button type="button" data-riddler-back>Back</button>),
        ~s(<p id="n" data-riddler-unknown="x">Cannot be sent.</p>)
      ],
      "no empty heading" => [~s(<h2 class="a"> </h2>), ~s(<h1></h1>)],
      "aria-labelledby names an id in the markup" => [
        ~s(<section class="a" aria-labelledby="missing"></section>),
        ~s(<section class="a" aria-labelledby=""></section>)
      ],
      "no duplicate id" => [~s(<h1 id="t">a</h1><h2 id="t">b</h2>)],
      "a progress bar has a name, a max and a value within it" => [
        ~s(<progress class="a" aria-label="P" value="4" max="3"></progress>),
        ~s(<progress class="a" value="1" max="3"></progress>),
        ~s(<progress class="a" aria-label="P" value="1"></progress>),
        ~s(<progress class="a" aria-label="P" max="3"></progress>)
      ],
      "every input has a label naming it" => [
        ~s(<textarea class="a" id="notes"></textarea>),
        ~s(<legend id="l"> </legend><input class="a" id="s" aria-labelledby="l"/>),
        ~s(<input class="a" id="pin" type="password"/>),
        ~s(<label for="other">PIN</label><input class="a" id="pin"/>),
        ~s(<label for="pin"> </label><input class="a" id="pin"/>),
        ~s(<input class="a" type="text"/>)
      ],
      "aria-describedby names ids in the markup" => [
        ~s(<input class="a" aria-describedby="missing"/>),
        ~s(<p id="h">x</p><input class="a" aria-describedby="h missing"/>),
        ~s(<input class="a" aria-describedby=""/>)
      ],
      "every fieldset opens on a legend with text" => [
        ~s(<fieldset class="a"><input class="b"/></fieldset>),
        ~s(<fieldset class="a"><legend class="l"> </legend></fieldset>),
        ~s(<fieldset class="a"><p>x</p><legend class="l">Card</legend></fieldset>)
      ],
      "every select is named by a label or by text it is labelled by" => [
        ~s(<select class="a" id="s"></select>),
        ~s(<legend id="l"> </legend><select class="a" aria-labelledby="l"></select>),
        ~s(<label for="other">Card</label><select class="a" id="s"></select>),
        ~s(<select class="a" aria-labelledby="missing"></select>),
        ~s(<select class="a" id="s" aria-labelledby="s"><option>A</option></select>)
      ],
      "every button has text" => [
        ~s(<button class="a" type="submit"></button>),
        ~s(<button class="a" type="button">  </button>),
        ~s(<button class="a" type="button"><span></span></button>),
        ~s(<button class="a" type="submit">Continue</button><button class="b" type="button"></button>)
      ],
      "every button says its type" => [
        ~s(<button class="a">Continue</button>),
        ~s(<button class="a" type="">Continue</button>),
        ~s(<button class="a" type="reset">Clear</button>),
        ~s(<button class="a" data-type="submit">Continue</button>),
        ~s(<button class="a" type="submit">Continue</button><button class="b">Back</button>)
      ],
      "aria-invalid only on a form control that names a finding" => [
        ~s(<input class="a" aria-invalid="true"/>),
        ~s(<p id="h" class="h">Help</p><input class="a" aria-invalid="true" aria-describedby="h"/>),
        ~s(<p id="f" class="f" data-riddler-finding="x">F</p><div class="a" aria-invalid="true" aria-describedby="f"></div>),
        ~s(<input class="a" aria-invalid="false"/>)
      ],
      "focus moves only to a finding in the markup that can take it" => [
        ~s(<span class="a" hidden phx-mounted="[[&quot;focus&quot;,{&quot;to&quot;:&quot;#f&quot;}]]"></span>),
        ~s(<p id="f" class="f" data-riddler-finding="x">F</p><span class="a" phx-mounted="[[&quot;focus&quot;,{&quot;to&quot;:&quot;#f&quot;}]]"></span>),
        ~s(<p id="h" class="h" tabindex="-1">Help</p><span class="a" phx-mounted="[[&quot;focus&quot;,{&quot;to&quot;:&quot;#h&quot;}]]"></span>)
      ],
      "a disabled button names text that says why" => [
        ~s(<button class="a" type="submit" disabled>Continue</button>),
        ~s(<button class="a" type="submit" disabled aria-describedby="n">Continue</button>),
        ~s(<p id="n" class="n"> </p><button class="a" type="submit" disabled aria-describedby="n">Go</button>),
        ~s(<p id="n" class="n">Why.</p><button class="a" type="submit" disabled aria-describedby="">Go</button>)
      ],
      "every image carries an alt attribute" => [
        ~s(<img src="/a.png" class="a">),
        ~s(<img src="/a.png" class="a" data-alt="">),
        ~s(<img src="/a.png" class="a" alt="Riverside"><img src="/b.png" class="b">)
      ],
      "every link has an href and text" => [
        ~s(<a class="a">Rules</a>),
        ~s(<a class="a" href="">Rules</a>),
        ~s(<a class="a" href="/rules"> </a>),
        ~s(<a class="a" href="/rules"><span></span></a>)
      ],
      "a link submits nothing and raises no outcome" => [
        ~s(<a class="a" href="/r" phx-click="submit">Rules</a>),
        ~s(<a class="a" href="/r" name="outcome" value="rules_read">Rules</a>),
        ~s(<button class="b" type="submit"><a class="a" href="/r">Rules</a></button>),
        ~s(<a class="a" href="/r" data-riddler-outcome="rules_read">Rules</a>)
      ],
      "a divider is an hr that keeps its separator role" => [
        ~s(<hr class="a" role="presentation">),
        ~s(<hr class="a" aria-hidden="true">),
        ~s(<div class="a" data-riddler-element="divider"></div>)
      ],
      "every option description is named by its option" => [
        ~s(<input class="a" id="o"/><p id="d" class="d" data-riddler-option-description="adult">18 and over.</p>),
        ~s(<option class="a" aria-describedby="x">A</option><dd id="d" class="d" data-riddler-option-description="adult">18.</dd>),
        ~s(<p class="d" data-riddler-option-description="adult">18 and over.</p>)
      ],
      "a list attribute names a datalist in the markup" => [
        ~s(<input class="a" list="missing"/>),
        ~s(<p id="o">x</p><input class="a" list="o"/>),
        ~s(<input class="a" list=""/>)
      ],
      "a slider carries a min and a max" => [
        ~s(<input class="a" type="range"/>),
        ~s(<input class="a" type="range" min="1"/>),
        ~s(<input class="a" type="range" max="10"/>)
      ],
      "an aria-label is not blank and sits on a node that takes a name" => [
        ~s(<div class="a" aria-label="Email"><input class="b" id="e"/></div>),
        ~s(<p class="a" aria-label="Reminders">Weekly.</p>),
        ~s(<span class="a" aria-label="x">x</span>),
        ~s(<input class="a" aria-label=""/>),
        ~s(<button class="a" type="submit" aria-label="  ">Go</button>)
      ],
      "an accessible description is hidden text named last by its element" => [
        ~s(<input class="a"/><span id="d" hidden class="d" data-riddler-accessible-description>More.</span>),
        ~s(<input class="a" aria-describedby="d h"/><p id="h">x</p><span id="d" hidden class="d" data-riddler-accessible-description>More.</span>),
        ~s(<input class="a" aria-describedby="d"/><span id="d" class="d" data-riddler-accessible-description>More.</span>),
        ~s(<input class="a" aria-describedby="d"/><span id="d" hidden class="d" data-riddler-accessible-description> </span>),
        ~s(<span hidden class="d" data-riddler-accessible-description>More.</span>)
      ],
      "a control named by aria-label is not also aria-labelledby" => [
        ~s(<legend id="l">Card</legend><select class="a" aria-label="Card type" aria-labelledby="l"></select>),
        ~s(<legend id="l">Card</legend><input class="a" aria-labelledby="l" aria-label="Card type"/>)
      ],
      "radios and checkboxes sharing a name sit in a fieldset with a legend" => [
        ~s(<div class="a"><input class="b" type="radio" name="card" id="x"/><input class="b" type="radio" name="card" id="y"/></div>),
        ~s(<fieldset class="a"><input class="b" type="checkbox" name="b[]"/><input class="b" type="checkbox" name="b[]"/></fieldset>),
        ~s(<fieldset class="a"><legend class="l">Card</legend><input class="b" type="radio" name="card"/></fieldset><input class="b" type="radio" name="card"/>),
        ~s(<div class="a" data-riddler-element="choice_question"><p>Card</p></div>)
      ],
      "a finding drawn for a question marks its controls invalid and names it" => [
        ~s(<div class="a" data-riddler-key="e"><input class="b" id="i"/><p id="f" class="f" tabindex="-1" data-riddler-finding="x">F</p></div>),
        ~s(<div class="a" data-riddler-key="e"><input class="b" aria-invalid="true"/><p id="f" class="f" tabindex="-1" data-riddler-finding="x">F</p></div>),
        ~s(<fieldset class="a" data-riddler-key="e"><input class="b" type="radio" aria-invalid="true" aria-describedby="f"/><input class="b" type="radio" aria-describedby="f"/><p id="f" class="f" data-riddler-finding="x">F</p></fieldset>),
        ~s(<div class="a" data-riddler-key="e"><select class="b" aria-invalid="true" aria-describedby="h"></select><p id="f" class="f" data-riddler-finding="x">F</p></div>),
        ~s(<div class="a" data-riddler-key="e"><input class="b" aria-describedby="f"/><p id="f" class="f" data-riddler-finding="x">F</p></div>)
      ],
      "no positive tabindex" => [
        ~s(<input class="a" tabindex="1"/>),
        ~s(<p class="a" tabindex="2">x</p>),
        ~s(<p class="a" tabindex="soon">x</p>),
        ~s(<p class="a" tabindex="">x</p>)
      ],
      "nothing focusable is hidden" => [
        ~s(<div hidden><input class="a"/></div>),
        ~s(<button class="a" type="button" hidden>Go</button>),
        ~s(<div aria-hidden="true"><a class="a" href="/r">Rules</a></div>),
        ~s(<p class="a" hidden tabindex="-1">F</p>),
        ~s(<a class="a" href="/r" aria-hidden="true">Rules</a>),
        ~s(<button class="a" type="button" hidden="">Go</button>)
      ],
      "a group is a fieldset or a div, and a row is a div, each with no role" => [
        ~s(<section class="a" data-riddler-element="group"></section>),
        ~s(<div class="a" role="group" data-riddler-element="group"></div>),
        ~s(<fieldset class="a" data-riddler-element="row"></fieldset>),
        ~s(<div class="a" data-riddler-element="row" role="presentation"></div>),
        ~s(<ul class="a" data-riddler-element="row"></ul>)
      ],
      "a weight is drawn only on an element of a row" => [
        ~s(<div class="a" data-riddler-element="row" data-riddler-weight="1"></div>),
        ~s(<input class="a" data-riddler-weight="1"/>),
        ~s(<div class="g" data-riddler-element="group"><div class="a" data-riddler-weight="2"></div></div>),
        ~s(<div class="r" data-riddler-element="row"><div class="x"><input class="a" data-riddler-weight="1"/></div></div>)
      ],
      "the controls of one element are next to each other in focus order" => [
        ~s(<div data-riddler-key="a"><input class="a"/></div><div data-riddler-key="b"><input class="b"/></div><div data-riddler-key="a"><input class="c"/></div>),
        ~s(<div data-riddler-key="a"><input class="a"/></div><button class="b" type="button">Back</button><div data-riddler-key="a"><input class="c"/></div>)
      ]
    }

    for {name, check} <- rules(), markup <- Map.fetch!(bad, name) do
      assert check.(markup) != [], "#{name} passed bad markup: #{markup}"
    end

    good = ~s(<progress class="a" aria-label="P" value="3" max="3"></progress>)
    assert progress_named_and_bounded(good) == []
  end

  # Sabotage: render a style attribute on the frame's section.
  defp no_style(html) do
    Regex.scan(~r/<style\b|\sstyle=/, html) |> List.flatten()
  end

  # Sabotage: drop the class attribute from the text component's <p>.
  defp component_has_class(html) do
    ~r/<[a-z0-9]+\b([^>]*\bdata-riddler-(?:element|screen|title|progress|elements|label|input|help|held|legend|option|back|finding|focus|unknown|journey|waiting|done|accessible-description)\b[^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(&(&1 =~ ~r/\sclass="[^"\s][^"]*"/))
  end

  # Sabotage: drop the blank-text guard from the heading component.
  defp no_empty_heading(html) do
    ~r{<h([1-6])\b[^>]*>(.*?)</h\1>}s
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.filter(fn [_level, text] -> String.trim(text) == "" end)
  end

  # Sabotage: point the text question's label at an id its input does not carry.
  defp input_labelled(html) do
    labels =
      ~r{<label\b[^>]*\sfor="([^"]+)"[^>]*>(.*?)</label>}s
      |> Regex.scan(html, capture: :all_but_first)
      |> Enum.reject(fn [_for, text] -> String.trim(text) == "" end)
      |> Enum.map(&hd/1)

    texts = labelling_texts(html)

    ~r/<(?:input|textarea)\b([^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(fn attrs -> select_named?(attrs, labels, texts) end)
  end

  # Sabotage: drop the description id from the option input's aria-describedby.
  defp option_description_named(html) do
    named =
      ~r/aria-describedby="([^"]*)"/
      |> Regex.scan(html, capture: :all_but_first)
      |> List.flatten()
      |> Enum.flat_map(&String.split/1)

    ~r/<[a-z]+\b([^>]*\sdata-riddler-option-description="[^"]*"[^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(fn attrs ->
      case Regex.run(~r/\sid="([^"]+)"/, attrs) do
        [_, id] -> id in named
        nil -> false
      end
    end)
  end

  # Sabotage: name the datalist by an id the searchable input's list does not carry.
  defp list_names_datalist(html) do
    datalists =
      ~r/<datalist\b[^>]*\sid="([^"]+)"/
      |> Regex.scan(html, capture: :all_but_first)
      |> List.flatten()

    ~r/<input\b[^>]*\slist="([^"]*)"/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(&(&1 in datalists))
  end

  # Sabotage: drop max from the slider's input.
  defp slider_bounded(html) do
    ~r/<input\b([^>]*\stype="range"[^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(&(&1 =~ ~r/\smin="[^"]+"/ and &1 =~ ~r/\smax="[^"]+"/))
  end

  # Sabotage: name the secret question's held paragraph by an id it does not carry.
  defp describedby_resolves(html) do
    ids = ids(html)

    ~r/aria-describedby="([^"]*)"/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.flat_map(fn value ->
      case String.split(value) do
        [] -> [value]
        names -> Enum.reject(names, &(&1 in ids))
      end
    end)
  end

  # Sabotage: draw the choice question's legend after its options.
  defp fieldset_has_legend(html) do
    ~r{<fieldset\b[^>]*>\s*(.*?)</fieldset>}s
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(fn inner ->
      case Regex.run(~r{\A<legend\b[^>]*>(.*?)</legend>}s, inner) do
        [_, text] -> String.trim(text) != ""
        nil -> false
      end
    end)
  end

  # Sabotage: render the button component with no text.
  defp button_has_text(html) do
    ~r{<button\b[^>]*>(.*?)</button>}s
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.filter(&(&1 |> String.replace(~r/<[^>]*>/, "") |> String.trim() == ""))
  end

  # Sabotage: drop type="button" from the Back control.
  defp button_typed(html) do
    ~r/<button\b([^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(&(&1 =~ ~r/\stype="(?:submit|button)"/))
  end

  # Sabotage: point the select's aria-labelledby at an id the legend does not carry.
  defp select_named(html) do
    labels =
      ~r{<label\b[^>]*\sfor="([^"]+)"[^>]*>(.*?)</label>}s
      |> Regex.scan(html, capture: :all_but_first)
      |> Enum.reject(fn [_for, text] -> String.trim(text) == "" end)
      |> Enum.map(&hd/1)

    texts = labelling_texts(html)

    ~r/<select\b([^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(fn attrs -> select_named?(attrs, labels, texts) end)
  end

  # The ids of the elements whose text can name a form control.
  defp labelling_texts(html) do
    ~r{<([a-z0-9]+)\b[^>]*\sid="([^"]+)"[^>]*>(.*?)</\1>}s
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.reject(fn [tag, _id, text] ->
      tag in ~w(select textarea) or String.trim(text) == ""
    end)
    |> Enum.map(fn [_tag, id, _text] -> id end)
  end

  defp described_options do
    [
      %{
        "value" => "adult",
        "label" => "Adult card",
        "description" => "For patrons of 18 and over."
      },
      %{"value" => "child", "label" => "Child card"}
    ]
  end

  defp select_named?(attrs, labels, texts) do
    by_label =
      case Regex.run(~r/\sid="([^"]+)"/, attrs) do
        [_, id] -> id in labels
        nil -> false
      end

    by_text =
      case Regex.run(~r/\saria-labelledby="([^"]+)"/, attrs) do
        [_, names] -> names |> String.split() |> Enum.all?(&(&1 in texts))
        nil -> false
      end

    by_label or by_text or attrs =~ ~r/\saria-label="[^"\s][^"]*"/
  end

  @named_tags ~w(h1 h2 h3 h4 h5 h6 img hr a button input textarea select fieldset progress)

  # Sabotage: draw the text question's aria-label on its wrapper div instead of its input.
  defp aria_label_on_named_node(html) do
    ~r/<([a-z0-9]+)\b([^>]*\saria-label="([^"]*)"[^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.reject(fn [tag, _attrs, label] ->
      tag in @named_tags and String.trim(label) != ""
    end)
  end

  # Sabotage: drop the description id from the text question's aria-describedby.
  defp accessible_description_named(html) do
    last_named =
      ~r/aria-describedby="([^"]*)"/
      |> Regex.scan(html, capture: :all_but_first)
      |> List.flatten()
      |> Enum.flat_map(&(&1 |> String.split() |> Enum.take(-1)))

    ~r{<([a-z]+)\b([^>]*\sdata-riddler-accessible-description\b[^>]*)>(.*?)</\1>}s
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.reject(fn [_tag, attrs, text] ->
      id = attr_id(attrs)

      id != nil and id in last_named and attrs =~ ~r/\shidden(?:[\s=>]|$)/ and
        String.trim(text) != ""
    end)
  end

  defp attr_id(attrs) do
    case Regex.run(~r/\sid="([^"]+)"/, attrs) do
      [_, id] -> id
      nil -> nil
    end
  end

  # Sabotage: keep aria-labelledby on the select when the question carries a label.
  defp label_not_overridden(html) do
    ~r/<[a-z]+\b([^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.filter(&(&1 =~ ~r/\saria-label="/ and &1 =~ ~r/\saria-labelledby="/))
  end

  # Sabotage: label the section with a title id the <h1> does not carry.
  defp labelledby_resolves(html) do
    ids = ids(html)

    ~r/aria-labelledby="([^"]*)"/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.flat_map(fn value ->
      case String.split(value) do
        [] -> [value]
        names -> Enum.reject(names, &(&1 in ids))
      end
    end)
  end

  # Sabotage: give the elements container the title's id.
  defp ids_unique(html) do
    ids = ids(html)
    ids -- Enum.uniq(ids)
  end

  # Sabotage: drop aria-label from the frame's <progress>.
  defp progress_named_and_bounded(html) do
    ~r/<progress\b([^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(&progress_ok?/1)
  end

  defp progress_ok?(attrs) do
    named = attrs =~ ~r/\saria-label="[^"\s][^"]*"/ or attrs =~ ~r/\saria-labelledby="/

    with true <- named,
         [_, value] <- Regex.run(~r/\svalue="(\d+)"/, attrs),
         [_, max] <- Regex.run(~r/\smax="(\d+)"/, attrs) do
      String.to_integer(value) <= String.to_integer(max)
    else
      _ -> false
    end
  end

  # Sabotage: set aria-invalid on the text question's input whatever its findings.
  defp invalid_names_finding(html) do
    findings =
      ~r/<[a-z]+\b[^>]*\sid="([^"]+)"[^>]*\sdata-riddler-finding="/
      |> Regex.scan(html, capture: :all_but_first)
      |> List.flatten()

    ~r/<([a-z]+)\b([^>]*\saria-invalid="[^"]*"[^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.reject(fn [tag, attrs] ->
      described =
        case Regex.run(~r/\saria-describedby="([^"]*)"/, attrs) do
          [_, names] -> String.split(names)
          nil -> []
        end

      tag in ~w(input select textarea) and attrs =~ ~s( aria-invalid="true") and
        Enum.any?(described, &(&1 in findings))
    end)
  end

  # Sabotage: drop tabindex="-1" from the finding paragraph.
  defp focus_reaches_finding(html) do
    findings =
      ~r/<[a-z]+\b([^>]*\bdata-riddler-finding="[^>]*)>/
      |> Regex.scan(html, capture: :all_but_first)
      |> List.flatten()
      |> Enum.filter(&(&1 =~ ~s( tabindex="-1")))
      |> Enum.flat_map(&(Regex.run(~r/\sid="([^"]+)"/, &1, capture: :all_but_first) || []))

    ~r/\sphx-mounted="([^"]*)"/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.flat_map(fn json ->
      json
      |> String.replace("&quot;", "\"")
      |> String.replace("&amp;", "&")
      |> Jason.decode!()
      |> Enum.flat_map(&unreached_focus(&1, findings))
    end)
  end

  defp unreached_focus(["focus", %{"to" => "#" <> id}], findings),
    do: if(id in findings, do: [], else: [id])

  defp unreached_focus(command, _findings), do: [inspect(command)]

  # Sabotage: drop aria-describedby from the button component.
  defp disabled_button_says_why(html) do
    texts =
      ~r{<([a-z0-9]+)\b[^>]*\sid="([^"]+)"[^>]*>(.*?)</\1>}s
      |> Regex.scan(html, capture: :all_but_first)
      |> Enum.reject(fn [_tag, _id, text] ->
        text |> String.replace(~r/<[^>]*>/, "") |> String.trim() == ""
      end)
      |> Enum.map(fn [_tag, id, _text] -> id end)

    ~r/<button\b([^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.filter(&(&1 =~ ~r/\sdisabled(?:[\s=>]|$)/))
    |> Enum.reject(fn attrs ->
      case Regex.run(~r/\saria-describedby="([^"]+)"/, attrs) do
        [_, ids] -> Enum.any?(String.split(ids), &(&1 in texts))
        nil -> false
      end
    end)
  end

  # Sabotage: draw the image's alt only where it is not empty.
  defp image_has_alt(html) do
    ~r/<img\b([^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(&(&1 =~ ~r/\salt="[^"]*"/))
  end

  # Sabotage: draw the link with no text.
  defp link_has_href_and_text(html) do
    ~r{<a\b([^>]*)>(.*?)</a>}s
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.reject(fn [attrs, text] ->
      attrs =~ ~r/\shref="[^"\s][^"]*"/ and
        text |> String.replace(~r/<[^>]*>/, "") |> String.trim() != ""
    end)
  end

  # Sabotage: give the link a phx-click that pushes its key as an outcome.
  defp link_submits_nothing(html) do
    links =
      ~r/<a\b([^>]*)>/
      |> Regex.scan(html, capture: :all_but_first)
      |> List.flatten()
      |> Enum.filter(&(&1 =~ ~r/\s(?:phx-[a-z-]+|name|value|type|form|formaction)=|outcome/))

    nested =
      ~r{<button\b[^>]*>(?:(?!</button>).)*<a\b}s
      |> Regex.scan(html)
      |> List.flatten()

    links ++ nested
  end

  # Sabotage: draw the divider as a <div>.
  defp divider_is_separator(html) do
    hrs =
      ~r/<hr\b([^>]*)>/
      |> Regex.scan(html, capture: :all_but_first)
      |> List.flatten()
      |> Enum.filter(fn attrs ->
        (attrs =~ ~r/\srole="/ and not (attrs =~ ~s( role="separator"))) or
          attrs =~ ~s( aria-hidden="true")
      end)

    not_hr =
      ~r/<(?!hr\b)([a-z0-9]+)\b[^>]*\sdata-riddler-element="divider"/
      |> Regex.scan(html)
      |> List.flatten()

    hrs ++ not_hr
  end

  # Sabotage: draw the choice question as a <div> in place of its <fieldset>.
  defp choice_grouped(html) do
    in_fieldsets =
      ~r{<fieldset\b[^>]*>\s*(.*?)</fieldset>}s
      |> Regex.scan(html, capture: :all_but_first)
      |> List.flatten()
      |> Enum.filter(fn inner ->
        case Regex.run(~r{\A<legend\b[^>]*>(.*?)</legend>}s, inner) do
          [_, text] -> String.trim(text) != ""
          nil -> false
        end
      end)
      |> Enum.flat_map(&choice_names/1)
      |> Enum.frequencies()

    shared =
      html
      |> choice_names()
      |> Enum.frequencies()
      |> Enum.filter(fn {_name, count} -> count > 1 end)
      |> Enum.reject(fn {name, count} -> Map.get(in_fieldsets, name) == count end)
      |> Enum.map(&elem(&1, 0))

    not_fieldset =
      ~r/<(?!fieldset\b)([a-z0-9]+)\b[^>]*\sdata-riddler-element="choice_question"/
      |> Regex.scan(html)
      |> List.flatten()

    shared ++ not_fieldset
  end

  defp choice_names(html) do
    ~r/<input\b([^>]*\stype="(?:radio|checkbox)"[^>]*)>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.map(&(Regex.run(~r/\sname="([^"]*)"/, &1, capture: :all_but_first) || [nil]))
    |> List.flatten()
  end

  # Sabotage: drop aria-invalid from the choice question's option inputs.
  defp finding_marks_controls(html) do
    tags = tags(html)

    for {"p", attrs, ancestors} <- tags,
        attrs =~ ~r/\sdata-riddler-finding="/,
        key <- [owner_key([attrs | Enum.map(ancestors, &elem(&1, 1))])],
        key != nil,
        id <- [attr_id(attrs)],
        {tag, control, control_ancestors} <- tags,
        control?(tag, control),
        owner_key([control | Enum.map(control_ancestors, &elem(&1, 1))]) == key,
        not (control =~ ~s( aria-invalid="true") and id in described_ids(control)) do
      {key, id, tag}
    end
  end

  # Sabotage: draw tabindex="1" on the finding paragraph.
  defp no_positive_tabindex(html) do
    ~r/\stabindex="([^"]*)"/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
    |> Enum.reject(&(&1 =~ ~r/\A(?:-\d+|0)\z/))
  end

  # Sabotage: give the frame's hidden focus trigger tabindex="-1".
  defp nothing_focusable_hidden(html) do
    for {tag, attrs, ancestors} <- tags(html),
        focusable?(tag, attrs) or attrs =~ ~r/\stabindex="/,
        Enum.any?([attrs | Enum.map(ancestors, &elem(&1, 1))], &hidden?/1) do
      {tag, attrs}
    end
  end

  # Sabotage: draw the screen's elements twice in elements/1.
  defp focus_keeps_element_together(html) do
    keys =
      html
      |> focus_order()
      |> Enum.map(&(&1 || :outside))
      |> Enum.chunk_by(& &1)
      |> Enum.map(&hd/1)

    Enum.reject(keys -- Enum.uniq(keys), &(&1 == :outside))
  end

  # The element key that owns each control a Tab press reaches, in the
  # order the document puts them: with no positive tabindex, that is the
  # order a visitor moves through.
  defp focus_order(html) do
    for {tag, attrs, ancestors} <- tags(html), focusable?(tag, attrs) do
      owner_key([attrs | Enum.map(ancestors, &elem(&1, 1))])
    end
  end

  defp collapsed_focus_order(html) do
    html |> focus_order() |> Enum.chunk_by(& &1) |> Enum.map(&hd/1)
  end

  # Sabotage: draw a row as a fieldset in row/1.
  defp containers_drawn_plainly(html) do
    for {tag, attrs, _ancestors} <- tags(html),
        [kind] <- [
          Regex.run(~r/\sdata-riddler-element="(group|row)"/, attrs, capture: :all_but_first)
        ],
        not plain_container?(kind, tag, attrs) do
      {tag, attrs}
    end
  end

  defp plain_container?("group", tag, attrs),
    do: tag in ~w(fieldset div) and not (attrs =~ ~r/\srole=/)

  defp plain_container?("row", tag, attrs), do: tag == "div" and not (attrs =~ ~r/\srole=/)

  # Sabotage: draw a row's weight on the row instead of on its elements.
  defp weight_on_row_element(html) do
    for {tag, attrs, ancestors} <- tags(html),
        attrs =~ ~r/\sdata-riddler-weight="/,
        not row_element?(ancestors) do
      {tag, attrs}
    end
  end

  defp row_element?([{"div", parent} | _rest]), do: parent =~ ~s( data-riddler-element="row")
  defp row_element?(_ancestors), do: false

  @void_tags ~w(area base br col embed hr img input link meta source track wbr)

  # Every opening tag in document order, with the open tags around it,
  # innermost first.
  defp tags(html) do
    ~r{<(/?)([a-z][a-z0-9]*)\b([^>]*?)(/?)>}
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.reduce({[], []}, fn
      ["/", tag, _attrs, _self], {stack, acc} ->
        {close_tag(stack, tag), acc}

      ["", tag, attrs, self_closing], {stack, acc} ->
        acc = [{tag, attrs, stack} | acc]

        if tag in @void_tags or self_closing == "/",
          do: {stack, acc},
          else: {[{tag, attrs} | stack], acc}
    end)
    |> elem(1)
    |> Enum.reverse()
  end

  defp close_tag(stack, tag) do
    case Enum.split_while(stack, fn {open, _attrs} -> open != tag end) do
      {_inner, [_open | rest]} -> rest
      {_inner, []} -> stack
    end
  end

  defp owner_key(attrs_list) do
    Enum.find_value(attrs_list, fn attrs ->
      case Regex.run(~r/\sdata-riddler-key="([^"]*)"/, attrs) do
        [_, key] -> key
        nil -> nil
      end
    end)
  end

  defp control?(tag, attrs) when tag in ~w(input select textarea),
    do: not (attrs =~ ~s( type="hidden"))

  defp control?(_tag, _attrs), do: false

  defp focusable?(tag, attrs) do
    cond do
      Regex.run(~r/\stabindex="(-\d+)"/, attrs) -> false
      attrs =~ ~r/\sdisabled(?:[\s=]|\z)/ -> false
      attrs =~ ~r/\stabindex="/ -> true
      tag == "a" -> attrs =~ ~r/\shref="/
      tag in ~w(button select textarea) -> true
      tag == "input" -> not (attrs =~ ~s( type="hidden"))
      true -> false
    end
  end

  defp hidden?(attrs),
    do: attrs =~ ~r/\shidden(?:[\s=]|\z)/ or attrs =~ ~s( aria-hidden="true")

  defp described_ids(attrs) do
    case Regex.run(~r/\saria-describedby="([^"]*)"/, attrs) do
      [_, ids] -> String.split(ids)
      nil -> []
    end
  end

  defp finding(code, element_key, author_message \\ nil) do
    %{
      "code" => code,
      "message" => "m",
      "element_key" => element_key,
      "author_message" => author_message
    }
  end

  defp refused(screen_level?) do
    findings =
      [
        finding("response.format", "reminder_email"),
        finding("response.required", "card_pin"),
        finding("response.required", "card_type"),
        finding("response.required", "agrees_to_rules")
      ] ++ if(screen_level?, do: [finding("submit.missing_field", nil)], else: [])

    assigns = %{
      screen: %{
        @screen
        | "elements" => [
            %{"type" => "text_question", "key" => "reminder_email"},
            %{"type" => "secret_question", "key" => "card_pin"},
            %{"type" => "choice_question", "key" => "card_type"},
            %{"type" => "boolean_question", "key" => "agrees_to_rules"}
          ]
      },
      findings: findings,
      email: %{"key" => "reminder_email", "label" => "Email", "help" => "Weekly."},
      pin: %{"key" => "card_pin", "label" => "Card PIN", "held" => true},
      card: %{
        "key" => "card_type",
        "label" => "Card",
        "select" => "one",
        "help" => "Ask.",
        "answer_options" => [%{"value" => "adult", "label" => "Adult card"}]
      },
      rules: %{"key" => "agrees_to_rules", "label" => "I agree."}
    }

    rendered_to_string(~H"""
    <Components.frame screen={@screen} findings={@findings}>
      <Components.text_question element={@email} findings={@findings} />
      <Components.secret_question element={@pin} findings={@findings} />
      <Components.choice_question element={@card} findings={@findings} />
      <Components.boolean_question element={@rules} findings={@findings} />
    </Components.frame>
    """)
  end

  defp drawn_elements(extra) do
    assigns = %{
      screen: %{
        "key" => "details",
        "elements" =>
          [
            %{"type" => "heading", "key" => "details_heading", "level" => 1, "text" => "Details"},
            %{"type" => "text", "key" => "address_note", "text" => "Your address."},
            %{"type" => "text_question", "key" => "reminder_email", "label" => "Email"},
            %{"type" => "secret_question", "key" => "card_pin", "label" => "PIN", "held" => true},
            %{
              "type" => "choice_question",
              "key" => "card_type",
              "label" => "Card",
              "select" => "one",
              "answer_options" => [%{"value" => "adult", "label" => "Adult card"}]
            },
            %{"type" => "boolean_question", "key" => "agrees_to_rules", "label" => "I agree."},
            %{
              "type" => "button",
              "key" => "details_continue",
              "label" => "Continue",
              "outcome" => "details_submitted"
            }
          ] ++ extra
      },
      moves: %{"outcomes" => ["details_submitted"], "back" => true}
    }

    rendered_to_string(~H"""
    <Components.frame screen={@screen}>
      <Components.elements screen={@screen} moves={@moves} />
    </Components.frame>
    """)
  end

  # One element of every kind the package draws, each with an authored
  # accessible label and description.
  defp accessible_elements do
    a11y = fn element, label ->
      Map.merge(element, %{
        "accessible_label" => label,
        "accessible_description" => "More about #{element["key"]}."
      })
    end

    assigns = %{
      screen: %{
        "key" => "details",
        "title" => "Patron registration",
        "elements" => [
          a11y.(
            %{"type" => "heading", "key" => "details_heading", "level" => 2, "text" => "Details"},
            "Your details"
          ),
          a11y.(%{"type" => "text", "key" => "address_note", "text" => "Your address."}, "Note"),
          a11y.(
            %{"type" => "image", "key" => "branch_photo", "src" => "/r.png", "alt" => ""},
            "The Riverside branch"
          ),
          a11y.(%{"type" => "divider", "key" => "details_rule"}, "End of the details"),
          a11y.(
            %{
              "type" => "link",
              "key" => "lending_rules",
              "label" => "Rules",
              "href" => "/lending-rules"
            },
            "Read the lending rules"
          ),
          a11y.(
            %{
              "type" => "text_question",
              "key" => "reminder_email",
              "label" => "Email",
              "help" => "Weekly."
            },
            "Email for reminders"
          ),
          a11y.(
            %{"type" => "secret_question", "key" => "card_pin", "label" => "PIN", "held" => true},
            "Card PIN"
          ),
          a11y.(
            %{
              "type" => "choice_question",
              "key" => "card_type",
              "label" => "Card",
              "select" => "one",
              "help" => "Ask.",
              "answer_options" => described_options()
            },
            "Card type"
          ),
          a11y.(
            %{"type" => "boolean_question", "key" => "agrees_to_rules", "label" => "I agree."},
            "I agree to the lending rules"
          ),
          a11y.(
            %{
              "type" => "button",
              "key" => "details_continue",
              "label" => "Continue",
              "outcome" => "details_submitted"
            },
            "Continue to the card"
          )
        ]
      },
      moves: %{"outcomes" => ["details_submitted"], "back" => true},
      findings: [finding("response.required", "reminder_email")]
    }

    rendered_to_string(~H"""
    <Components.frame screen={@screen} findings={@findings}>
      <Components.elements screen={@screen} moves={@moves} findings={@findings} />
      <Components.back screen={@screen} moves={@moves} />
    </Components.frame>
    """)
  end

  # Patron registration's name screen as a tree: a titled card group holding
  # a row of two weighted questions and an untitled group, then a question
  # and the button on the screen's own list. `fields` are merged into each
  # group and the row.
  defp tree(fields, opts \\ []) do
    container = fn element -> Map.merge(element, fields) end

    row =
      container.(%{
        "type" => "row",
        "key" => "name_row",
        "align" => "start",
        "justify" => "space_between",
        "elements" => [
          %{
            "type" => "text_question",
            "key" => "given_name",
            "label" => "Given name",
            "weight" => 1
          },
          %{
            "type" => "text_question",
            "key" => "family_name",
            "label" => "Family name",
            "weight" => 2
          }
        ]
      })

    guardian =
      container.(%{
        "type" => "group",
        "key" => "guardian_group",
        "elements" =>
          [%{"type" => "text_question", "key" => "guardian_name", "label" => "Their name"}] ++
            if(opts[:unknown],
              do: [%{"type" => "rating_question", "key" => "visit_rating"}],
              else: []
            )
      })

    card =
      container.(%{
        "type" => "group",
        "key" => "name_card",
        "title" => "Name on your card",
        "style" => "card",
        "elements" => [row, guardian]
      })

    assigns = %{
      screen: %{
        "key" => "patron_name",
        "title" => "Your name",
        "elements" => [
          card,
          %{"type" => "boolean_question", "key" => "agrees_to_rules", "label" => "I agree."},
          %{
            "type" => "button",
            "key" => "name_next",
            "label" => "Continue",
            "outcome" => "name_submitted"
          }
        ]
      },
      moves: %{"outcomes" => ["name_submitted"], "back" => true},
      findings: Keyword.get(opts, :findings, [])
    }

    rendered_to_string(~H"""
    <Components.frame screen={@screen} findings={@findings}>
      <Components.elements screen={@screen} moves={@moves} findings={@findings} />
    </Components.frame>
    """)
  end

  defp hosted_elements do
    assigns = %{
      screen: %{
        "key" => "details",
        "elements" => [
          %{"type" => "branch_map", "key" => "pickup_branch"},
          %{
            "type" => "button",
            "key" => "details_continue",
            "label" => "Continue",
            "outcome" => "details_submitted"
          }
        ]
      },
      moves: %{"outcomes" => ["details_submitted"], "back" => true},
      components: %{"branch_map" => &branch_map/1}
    }

    rendered_to_string(~H"""
    <Components.frame screen={@screen}>
      <Components.elements screen={@screen} moves={@moves} components={@components} />
    </Components.frame>
    """)
  end

  defp branch_map(assigns) do
    ~H"""
    <p class="branch-map" data-riddler-element="branch_map">Riverside branch</p>
    """
  end

  defp ids(html) do
    ~r/\sid="([^"]*)"/ |> Regex.scan(html, capture: :all_but_first) |> List.flatten()
  end

  defp frame(screen, progress) do
    assigns = %{screen: screen, progress: progress}

    rendered_to_string(~H"""
    <Components.frame screen={@screen} progress={@progress}>
      <Components.text element={%{"key" => "note", "text" => "Welcome."}} />
    </Components.frame>
    """)
  end

  defp composed do
    assigns = %{screen: @screen}

    rendered_to_string(~H"""
    <Components.frame screen={@screen} progress={%{"step" => 2, "of" => 3}}>
      <Components.heading element={%{"key" => "details_heading", "level" => 1, "text" => "Details"}} />
      <Components.heading element={%{"key" => "blank_heading", "level" => 2, "text" => ""}} />
      <Components.text element={%{"key" => "address_note", "text" => "Your address."}} />
    </Components.frame>
    """)
  end

  defp heading(level, text) do
    assigns = %{element: %{"key" => "card_heading", "level" => level, "text" => text}}
    rendered_to_string(~H"<Components.heading element={@element} />")
  end

  defp text(text, style \\ nil) do
    assigns = %{element: %{"key" => "address_note", "text" => text, "style" => style}}
    rendered_to_string(~H"<Components.text element={@element} />")
  end

  defp image(fields) do
    element =
      Map.merge(
        %{
          "type" => "image",
          "key" => "branch_photo",
          "src" => "https://library.example.org/branches/riverside.png",
          "alt" => "The front of the Riverside branch"
        },
        fields
      )

    assigns = %{element: element}
    rendered_to_string(~H"<Components.image element={@element} />")
  end

  defp divider do
    assigns = %{element: %{"type" => "divider", "key" => "details_rule"}}
    rendered_to_string(~H"<Components.divider element={@element} />")
  end

  defp link_html(fields) do
    element =
      Map.merge(
        %{
          "type" => "link",
          "key" => "lending_rules",
          "label" => "Read the lending rules",
          "href" => "https://library.example.org/lending-rules"
        },
        fields
      )

    assigns = %{element: element}
    rendered_to_string(~H"<Components.link element={@element} />")
  end

  defp displayed do
    assigns = %{
      screen: %{
        "key" => "details",
        "title" => "Patron registration",
        "elements" => [
          %{
            "type" => "image",
            "key" => "branch_photo",
            "src" => "/images/riverside.png",
            "alt" => "",
            "size" => "banner"
          },
          %{"type" => "divider", "key" => "details_rule"},
          %{
            "type" => "link",
            "key" => "lending_rules",
            "label" => "Read the lending rules",
            "href" => "/lending-rules",
            "style" => "inline"
          },
          %{
            "type" => "text",
            "key" => "address_note",
            "text" => "Bring a proof of address.",
            "style" => "caption"
          },
          %{
            "type" => "button",
            "key" => "details_continue",
            "label" => "Continue",
            "outcome" => "details_submitted"
          }
        ]
      },
      moves: %{"outcomes" => ["details_submitted"], "back" => true}
    }

    rendered_to_string(~H"""
    <Components.frame screen={@screen}>
      <Components.elements screen={@screen} moves={@moves} />
      <Components.back screen={@screen} moves={@moves} />
    </Components.frame>
    """)
  end

  defp datetime_question(fields, findings) do
    element =
      Map.merge(
        %{
          "type" => "text_question",
          "key" => "pickup_at",
          "label" => "Preferred pickup appointment",
          "format" => "datetime"
        },
        fields
      )

    assigns = %{element: element, findings: findings}

    rendered_to_string(
      ~H|<Components.text_question element={@element} findings={@findings} time_zone="America/Denver" />|
    )
  end

  defp text_question(fields, findings \\ []) do
    element =
      Map.merge(
        %{
          "type" => "text_question",
          "key" => "reminder_email",
          "label" => "Email",
          "format" => "email"
        },
        fields
      )

    assigns = %{element: element, findings: findings}
    rendered_to_string(~H"<Components.text_question element={@element} findings={@findings} />")
  end

  defp secret_question(fields, findings \\ []) do
    element =
      Map.merge(
        %{
          "type" => "secret_question",
          "key" => "card_pin",
          "label" => "Card PIN",
          "held" => false
        },
        fields
      )

    assigns = %{element: element, findings: findings}
    rendered_to_string(~H"<Components.secret_question element={@element} findings={@findings} />")
  end

  defp choice_question(fields, findings \\ []) do
    element =
      Map.merge(
        %{
          "type" => "choice_question",
          "key" => "card_type",
          "label" => "Which library card would you like?",
          "select" => "one",
          "answer_options" => [
            %{"value" => "adult", "label" => "Adult card"},
            %{"value" => "child", "label" => "Child card"}
          ]
        },
        fields
      )

    assigns = %{element: element, findings: findings}
    rendered_to_string(~H"<Components.choice_question element={@element} findings={@findings} />")
  end

  defp boolean_question(fields, findings \\ []) do
    element =
      Map.merge(
        %{
          "type" => "boolean_question",
          "key" => "agrees_to_rules",
          "label" => "I agree to the borrowing rules."
        },
        fields
      )

    assigns = %{element: element, findings: findings}

    rendered_to_string(
      ~H"<Components.boolean_question element={@element} findings={@findings} />"
    )
  end

  defp choices do
    assigns = %{
      screen: @screen,
      card: %{
        "key" => "card_type",
        "label" => "Card",
        "select" => "one",
        "style" => "dropdown",
        "help" => "Ask at the desk.",
        "answer_options" => [%{"value" => "adult", "label" => "Adult card"}]
      },
      branches: %{
        "key" => "pickup_branches",
        "label" => "Branches",
        "select" => "many",
        "help" => "Any.",
        "answer_options" => [
          %{"value" => "riverside", "label" => "Riverside"},
          %{"value" => "hillcrest", "label" => "Hillcrest"}
        ]
      },
      rules: %{"key" => "agrees_to_rules", "label" => "I agree.", "help" => "Twelve items."}
    }

    rendered_to_string(~H"""
    <Components.frame screen={@screen}>
      <Components.choice_question element={@card} />
      <Components.choice_question element={@branches} />
      <Components.boolean_question element={@rules} />
    </Components.frame>
    """)
  end

  @moves %{"outcomes" => ["details_submitted", "card_type_changed"], "back" => true}

  defp button(fields) do
    element =
      Map.merge(
        %{
          "type" => "button",
          "key" => "details_continue",
          "label" => "Continue",
          "outcome" => "details_submitted"
        },
        fields
      )

    assigns = %{element: element, moves: @moves}
    rendered_to_string(~H"<Components.button element={@element} moves={@moves} />")
  end

  defp back do
    assigns = %{screen: @screen, moves: @moves}
    rendered_to_string(~H"<Components.back screen={@screen} moves={@moves} />")
  end

  defp moves do
    assigns = %{
      screen: @screen,
      moves: @moves,
      email: %{"key" => "reminder_email", "label" => "Email", "required" => true},
      continue: %{
        "key" => "details_continue",
        "label" => "Continue",
        "outcome" => "details_submitted",
        "style" => "primary"
      },
      change: %{
        "key" => "details_change",
        "label" => "Change card type",
        "outcome" => "card_type_changed",
        "validates" => false
      }
    }

    rendered_to_string(~H"""
    <Components.frame screen={@screen}>
      <Components.text_question element={@email} />
      <Components.button element={@continue} moves={@moves} />
      <Components.button element={@change} moves={@moves} />
      <Components.back screen={@screen} moves={@moves} />
    </Components.frame>
    """)
  end

  defp journey(state) do
    screen = %{
      "key" => "details",
      "title" => "Patron registration",
      "elements" => [
        %{"type" => "text_question", "key" => "reminder_email", "label" => "Email"},
        %{
          "type" => "secret_question",
          "key" => "card_pin",
          "label" => "Card PIN",
          "held" => true
        },
        %{
          "type" => "button",
          "key" => "details_continue",
          "label" => "Continue",
          "outcome" => "details_submitted"
        }
      ]
    }

    answer =
      case state do
        :screen ->
          %{
            "state" => "screen",
            "screen" => screen,
            "moves" => %{"outcomes" => ["details_submitted"], "back" => true},
            "progress" => %{"step" => 2, "of" => 3}
          }

        :waiting ->
          %{"state" => "waiting", "reason" => "card_number_pending", "retry_after_ms" => 5000}

        :done ->
          %{"state" => "done"}

        :refused ->
          nil
      end

    assigns = %{
      __changed__: nil,
      id: "registration",
      class: nil,
      answer: answer,
      findings: [
        finding("response.format", "reminder_email"),
        finding("response.invalid_shape", nil)
      ],
      finding_text: %{},
      refusals: 2,
      id_prefix: nil,
      components: %{},
      unknown_text: nil,
      time_zone: nil,
      waiting_text: "One moment.",
      done_text: "All done.",
      refused: state == :refused,
      refused_text: "There is nothing to show here.",
      myself: %Phoenix.LiveComponent.CID{cid: 1}
    }

    rendered_to_string(RiddlerLiveView.Journey.render(assigns))
  end

  defp questions do
    assigns = %{
      screen: @screen,
      email: %{"key" => "reminder_email", "label" => "Email", "help" => "Weekly."},
      pin: %{"key" => "card_pin", "label" => "Card PIN", "held" => true, "help" => "Four digits."}
    }

    rendered_to_string(~H"""
    <Components.frame screen={@screen}>
      <Components.text_question element={@email} />
      <Components.secret_question element={@pin} />
    </Components.frame>
    """)
  end
end

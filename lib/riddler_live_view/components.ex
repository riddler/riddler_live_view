defmodule RiddlerLiveView.Components do
  @moduledoc """
  Function components for a presented screen and its elements.

  `Riddler.Journey.present/3` answers a step of a Journey as data. For a
  screen, the answer's `"screen"` carries the screen's `"key"`, its
  `"title"` and its `"elements"`, and the answer carries `"progress"` only
  where the host supplied it. The components here render that data as plain
  semantic HTML:

    * `frame/1` draws the screen around its elements: the title, and
      progress when the answer carries it.
    * One component per element kind, named for the kind it renders:
      `heading/1`, `text/1`, `image/1`, `divider/1`, `link/1`,
      `text_question/1`, `secret_question/1`, `choice_question/1`,
      `boolean_question/1`, `button/1`, `group/1` and `row/1`.
    * `back/1` draws the Back control where the answer's `"moves"` let the
      visitor go back.
    * `elements/1` draws every element of a screen, in order, each through
      the component for its kind, a host's own kinds through the host's
      components, and an element of a kind it cannot draw not at all; the
      "Elements of a kind the package does not draw" section says what then
      happens to the screen's submit. A group or a row is drawn where the
      answer puts it, with its own elements inside it, drawn the same way.
      It tracks each element by its `"key"`, inside a group or a row as on
      the screen's own list, so a screen drawn again with an element
      revealed or hidden does not send again an element with a distinct
      string `"key"` that did not change.

  `link/1` and `button/1` share their names with components a Phoenix
  application already has, `Phoenix.Component.link/1` and the `button/1` of
  a generated `CoreComponents`, so a host aliases this module, or calls its
  components fully qualified, rather than importing it beside them.

  The markup carries no styling and no CSS framework class. Every component
  carries a `class` attribute, and a host may add its own classes through
  the `class` attribute each component takes. Every component also carries
  stable `data-riddler-*` attributes a host's stylesheet and tests can
  select on:

    * `data-riddler-element` on the markup of each element, whose value is
      the element's kind, the `"type"` the answer gives it (`"heading"`,
      `"text"`, `"image"`, `"divider"`, `"link"`, `"text_question"`,
      `"secret_question"`, `"choice_question"`, `"boolean_question"`,
      `"button"`, `"group"`, `"row"`);
    * `data-riddler-key` on the markup of each element, whose value is the
      element's `"key"`;
    * `data-riddler-screen` on the frame, whose value is the screen's
      `"key"`;
    * `data-riddler-title`, `data-riddler-progress` and
      `data-riddler-elements` on the frame's title, progress and the
      container its elements render in;
    * `data-riddler-label`, `data-riddler-input`, `data-riddler-help` and
      `data-riddler-held` on a question's label, its input, its help and
      the paragraph that says a secret question's value is held;
    * `data-riddler-legend` on a choice question's legend and on a titled
      group's, and
      `data-riddler-option` on each of its options, whose value is the
      option's `"value"`;
    * `data-riddler-select` on a choice question, `"one"` or `"many"`, and
      `data-riddler-min-selections` and `data-riddler-max-selections`
      where it carries those bounds under `"many"`;
    * `data-riddler-style` on a text question or a choice question, whose
      value is its `"style"` where it carries one, and
      `data-riddler-searchable` on a choice question, `"true"` where it is
      searchable;
    * `data-riddler-option-description` on an option's description, whose
      value is the option's `"value"`, and
      `data-riddler-option-descriptions` on the list of them drawn after a
      `<select>` or a datalist;
    * `data-riddler-outcome`, `data-riddler-validates` and
      `data-riddler-style` on a button, whose values are its `"outcome"`,
      `"true"` or `"false"` for whether it validates, and its `"style"`
      where it carries one;
    * `data-riddler-size` and `data-riddler-fit` on an image, whose values
      are its `"size"` and `"fit"` where it carries them, and
      `data-riddler-style` on a link, whose value is its `"style"` where it
      carries one;
    * `data-riddler-style` on a group, whose value is its `"style"` where it
      carries one, and `data-riddler-align` and `data-riddler-justify` on a
      row, whose values are its `"align"` and `"justify"` where it carries
      them;
    * `data-riddler-weight` on the markup of any element that carries a
      `"weight"` above zero, whose value is that weight; riddler presents a
      weight only on an element of a row, so in a presented answer only
      such an element carries it;
    * `data-riddler-accessible-description` on the hidden text of an
      element's accessible description;
    * `data-riddler-back` on the Back control;
    * `data-riddler-unknown` on the notice `elements/1` draws for a screen
      with elements it cannot draw, whose value is their kinds that are
      strings, space-separated, and
      `data-riddler-blocked` on a button that notice disables, whose value
      is the notice's `id`;
    * `data-riddler-finding` on each finding drawn, whose value is the
      finding's `"code"`, and `data-riddler-focus` on the frame's focus
      trigger, whose value is the `id` of the finding it moves focus to.

  A secret question's input never carries a value: no `value` attribute,
  whatever the element carries, and `autocomplete="off"`.

  A group is a `<fieldset>` opening on a `<legend>` with its title where it
  has one, and a `<div>` where it has none; a row is a `<div>` that adds no
  role. Both draw their elements inside them in the answer's order, so a
  visitor reads them, and reaches their controls, in that order whatever
  the host's stylesheet does with a row. A row's elements stand one after
  another until a stylesheet sets them side by side: the host's own,
  reading `data-riddler-align`, `data-riddler-justify` and
  `data-riddler-weight` as it chooses, or the one opt-in file the package
  ships, `priv/static/riddler_live_view.css`, which sets a row's elements
  side by side, a weight as each one's share of the row, and stacks them
  under a 40em viewport, and sets nothing else.

  A text's `"style"` is drawn as a class, `riddler-text-body` or
  `riddler-text-caption`, so a host's stylesheet can set a caption apart. An
  image's alt text is always drawn, as `alt=""` for a decorative image. A
  link is a plain `<a href>`: it submits no form and raises no outcome.

  ## Accessible label and description

  riddler presents, on an element of any kind, an `"accessible_label"`, the
  name an assistive technology gives the element where its visible text is
  not enough, and an `"accessible_description"`, a longer account it may read
  after the name, each where the document wrote one and rendered from its
  template. A component draws them on the node a visitor reaches:

    * the label is that node's `aria-label`: the `<h1>` to `<h6>` of a
      heading, the `<img>` of an image, the `<hr>` of a divider, the `<a>` of
      a link, the `<button>` of a button, the `<fieldset>` of a titled
      group, and the `<input>` or `<textarea>` of a text, secret or boolean
      question, not the `<div>` around it, which has no role to name;
    * a choice question's label is its `<fieldset>`'s `aria-label`, the
      name of the group its options sit in, since each option keeps its own
      label; where the options are drawn as a `<select>` or a search input,
      that control carries the label too, in place of the `aria-labelledby`
      that names it by the legend, since `aria-labelledby` would win over it;
    * the description is a `<span hidden>` drawn after the element, or after
      a question's help inside it, whose `id` is derived from `id_prefix` and
      the element's `"key"`; the node that carries the label names it last in
      its `aria-describedby`, after the ids already there: a question's
      findings, what is held and its help, in that order, and the notice that
      blocks a button. A choice question drawn as a `<select>` or a search
      input names its findings, its help and its description from that
      control as well as from its fieldset.

  A text draws no `aria-label`: its node is a paragraph, which ARIA does not
  let an author name, and an assistive technology reads its text. Its
  description is drawn and named all the same. So do an untitled group and
  a row, whose node is a `<div>` with no role.

  An image's `"alt"` stays its `alt`. Where the image carries a label too, the
  label is its `aria-label`, which an assistive technology reads in place of
  the `alt`; the `alt` is still what a browser shows where the image does not
  load. An image whose `"alt"` is empty is decorative until it carries a
  label: a named image is no longer hidden from an assistive technology.

  The label is drawn as riddler presents it, whatever the element's visible
  text says. A visitor who speaks a control's visible text to operate it is
  understood only where the label contains that text (WCAG 2.5.3, Label in
  Name); riddler's records leave the wording to the document's author, and
  the package neither checks it nor joins the two.

  An element that carries neither, or carries them blank, draws exactly the
  markup it draws without them: no `aria-label`, no hidden text and no `id`
  in `aria-describedby`. Each component takes an `id_prefix` for the
  description's `id`, and `elements/1` passes its own to every element.

  ## Findings

  When riddler refuses what the visitor submitted, the host holds a list of
  `Riddler.Finding` structs, or their wire form, a map with the string keys
  `"code"`, `"message"`, `"field"`, `"element_key"`, `"position"` and
  `"author_message"`. A host passes the same list as `findings` to the frame
  and to each question component, and each draws the findings that are its
  own:

    * a question draws, beside its input, every finding whose
      `element_key` is the question's `"key"`, names each in its input's
      `aria-describedby` ahead of its help, and sets `aria-invalid="true"`
      on its input; a choice question names them from its fieldset, and
      marks and names them on each of its inputs or its `<select>`;
    * the frame draws, above the elements, every finding that names no
      question of the screen: one with no `element_key`, and one whose
      `element_key` is not the key of a question among the screen's
      `"elements"`, inside a group or a row included, nor of an element of a
      kind the component map passed to the frame names, and names them in
      its `<section>`'s `aria-describedby`;
    * an element of a host's kind is drawn by the host's component, which is
      handed every finding, so a finding that names it is the component's to
      draw and the frame draws it not at all.

  A finding is a paragraph that can take focus, `tabindex="-1"`, and is
  never in the tab order. The text drawn is the finding's
  `"author_message"`, the text the document's author wrote for its code,
  where it is a non-blank string. Otherwise it is this package's own
  sentence for the code, which a host replaces code by code with the
  `finding_text` attribute. A finding's `"message"` is riddler's sentence for
  the host and is never drawn, so nothing a message quotes of a response
  reaches the page.

  The frame moves focus to the first finding when the findings appear: the
  first the frame draws itself, or else the first finding of the first
  question in the screen's `"elements"` that has one. It does so with a
  `phx-mounted` `Phoenix.LiveView.JS.focus/1` on a hidden trigger whose `id`
  names that finding, so focus moves whenever the first finding changes. A
  refusal that leaves the same first finding in place moves it again only
  where the host passes `refusals`, a count it changes on every refused
  submit, as `RiddlerLiveView.Journey` does: the trigger's `id` carries the
  count, so each refusal mounts a trigger of its own.

  Every `id` a component derives opens on its `id_prefix`, `"riddler"` by
  default, followed by the screen's or the question's `"key"`. A page that
  draws two screens at once, or two Journeys, passes each its own prefix, so
  no `id` is carried twice.

  ## Elements of a kind the package does not draw

  A screen may carry an element whose `"type"` is not one of the kinds
  above. A host whose screens carry kinds of its own passes `elements/1` a
  component map, `components`, that names, for each such type, the host's
  function component that draws it; that component is called with the
  element and the screen's `moves`, `findings`, `finding_text`,
  `blocked_by` and `id_prefix`, the prefix every `id` it derives opens on,
  as the package's own components' do, so that two Journeys on one page
  carry no `id` twice. A component map may not name a kind the package
  draws.

  An element whose kind neither the package nor the component map draws is
  not drawn, and the visitor may not submit the screen it is on:

    * `elements/1` draws a notice above the screen's elements saying that
      part of the screen cannot be shown, in the package's own sentence or
      the text the host passes as `unknown_text`;
    * every button it draws for the screen is drawn `disabled`, names the
      notice in its `aria-describedby` and carries `data-riddler-blocked`;
    * `unknown_kinds/2` answers the kinds of the screen that nothing draws,
      so a host, or the LiveComponent that embeds these components, refuses
      a submit of that screen whatever the browser sends: a disabled button
      is the browser's to honour, not a guarantee.

  The Back control is not a submit and is not disabled.

  ## Example

  A patron registration's details screen, from the answer riddler gives:

      <RiddlerLiveView.Components.frame screen={@answer["screen"]} progress={@answer["progress"]} findings={@findings}>
        <RiddlerLiveView.Components.heading element={heading} />
        <RiddlerLiveView.Components.text element={text} />
        <RiddlerLiveView.Components.text_question element={email} findings={@findings} />
        <RiddlerLiveView.Components.button element={continue} moves={@answer["moves"]} />
        <RiddlerLiveView.Components.back screen={@answer["screen"]} moves={@answer["moves"]} />
      </RiddlerLiveView.Components.frame>
  """

  use Phoenix.Component

  # This module draws the link element kind as link/1, so it does not take
  # Phoenix.Component.link/1.
  import Phoenix.Component, except: [link: 1]

  alias Phoenix.LiveView.JS
  alias RiddlerLiveView.LocalTime

  @question_types ~w(text_question secret_question choice_question boolean_question)

  @finding_text %{
    "response.required" => "Answer this question.",
    "response.format" => "This answer is not in the form asked for.",
    "response.out_of_range" => "This answer is outside the range allowed.",
    "response.not_an_option" => "Choose from the options given.",
    "response.invalid_shape" => "This answer could not be read."
  }

  @finding_fallback "This could not be accepted."

  @element_types ~w(heading text image divider link text_question secret_question choice_question boolean_question button group row)

  # The kinds that hold elements of their own, drawn where the answer puts
  # them with their elements inside.
  @containers ~w(group row)

  @unknown_fallback "Part of this screen cannot be shown here, so it cannot be sent."

  @doc """
  Draws a presented screen around its elements.

  The screen is a `<section>`. Its title, when the screen has one, is the
  section's `<h1>` and labels the section. Progress is drawn only when
  `progress` is given, as a `<progress>` whose value is the step and whose
  maximum is the number of steps; the package counts no steps itself. The
  elements render inside the frame's inner block.

  The title's `id` is derived from `id_prefix` and the screen's `"key"`, so
  a page that draws two frames of the same screen at once passes each its
  own `id_prefix`.

  Given `findings`, the frame draws, between its progress and its elements,
  each finding that names no question among the screen's `"elements"`, names
  them as the section's description, and moves focus to the first finding of
  the screen when the findings appear; the module's "Findings" section says
  which finding is first.

  Given `components`, the component map `elements/1` is passed, the frame
  draws no finding that names an element of a kind the map names: the
  host's component that draws the element is handed the findings. A
  component map `elements/1` refuses raises `ArgumentError` here too.

  The frame reads the questions from the `screen` it is given, so pass the
  answer's `"screen"` whole. A screen map without `"elements"` names no
  question, so the frame draws every finding, and a question the host draws
  inside the frame draws it again.
  """
  attr(:screen, :map,
    required: true,
    doc:
      "The answer's `\"screen\"`: its `\"key\"`, its `\"title\"`, a string or nil, and its `\"elements\"`."
  )

  attr(:findings, :list,
    default: [],
    doc:
      "The findings of a refused submit, `Riddler.Finding` structs or their wire form; the frame draws those no question of the screen draws."
  )

  attr(:finding_text, :map,
    default: %{},
    doc:
      "The text drawn, by finding code, for a finding whose author wrote no message, in place of the package's own."
  )

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  attr(:progress, :map,
    default: nil,
    doc:
      "The answer's `\"progress\"`, `\"step\"` of `\"of\"`, or nil where the host supplied none."
  )

  attr(:progress_label, :string,
    default: "Progress",
    doc: "The accessible name of the progress bar."
  )

  attr(:refusals, :integer,
    default: nil,
    doc:
      "The number of submits refused so far, where the host counts them; each new count moves focus to the first finding again."
  )

  attr(:components, :map,
    default: %{},
    doc:
      "The component map `elements/1` is passed: a finding that names an element of a kind it names is handed to the host's component, and the frame does not draw it."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the frame's own.")

  slot(:inner_block, required: true, doc: "The screen's elements.")

  @spec frame(map()) :: Phoenix.LiveView.Rendered.t()
  def frame(assigns) do
    %{screen: screen, findings: findings, finding_text: finding_text, id_prefix: prefix} =
      assigns

    components = assigns.components
    check_components!(components)
    questions = question_keys(screen["elements"])
    handed = questions ++ host_kind_keys(screen["elements"], components)

    screen_findings =
      findings
      |> List.wrap()
      |> Enum.reject(&(finding_field(&1, :element_key) in handed))
      |> drawn_findings(screen_id(prefix, screen["key"]), finding_text)

    focus = first_finding_id(screen_findings, questions, findings, prefix)

    assigns =
      assign(assigns,
        title: present_text(screen["title"]),
        title_id: screen_id(prefix, screen["key"]) <> "-title",
        screen_findings: screen_findings,
        described_by: described_by(screen_findings, []),
        focus: focus,
        focus_id: focus && focus_trigger_id(focus, assigns.refusals)
      )

    ~H"""
    <section
      class={["riddler-screen" | List.wrap(@class)]}
      data-riddler-screen={@screen["key"]}
      aria-labelledby={@title && @title_id}
      aria-describedby={@described_by}
    >
      <h1 :if={@title} id={@title_id} class="riddler-screen-title" data-riddler-title>
        {@title}
      </h1>
      <progress
        :if={@progress}
        class="riddler-progress"
        data-riddler-progress
        value={@progress["step"]}
        max={@progress["of"]}
        aria-label={@progress_label}
      >
        {@progress["step"]} / {@progress["of"]}
      </progress>
      <.finding_list findings={@screen_findings} />
      <span
        :if={@focus}
        id={@focus_id}
        hidden
        class="riddler-focus"
        data-riddler-focus={@focus}
        phx-mounted={JS.focus(to: "##{@focus}")}
      ></span>
      <div class="riddler-elements" data-riddler-elements>
        {render_slot(@inner_block)}
      </div>
    </section>
    """
  end

  @doc """
  Renders a `heading` element as the HTML heading of its `"level"`, `<h1>`
  to `<h6>`.

  A heading whose text is empty renders nothing: an empty heading names no
  section and is read out as a bare heading.

  Raises `ArgumentError` for a level outside 1 to 6, which riddler never
  presents.
  """
  attr(:element, :map,
    required: true,
    doc: "A `heading` element of the answer: its `\"key\"`, `\"level\"` and `\"text\"`."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the heading's own.")

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec heading(map()) :: Phoenix.LiveView.Rendered.t()
  def heading(assigns) do
    assigns =
      assign(assigns,
        tag: heading_tag(assigns.element["level"]),
        text: present_text(assigns.element["text"]),
        accessible: accessible(assigns.element, assigns.id_prefix)
      )

    ~H"""
    <.dynamic_tag
      :if={@text}
      tag_name={@tag}
      class={["riddler-heading" | List.wrap(@class)]}
      data-riddler-element="heading"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      aria-label={@accessible.label}
      aria-describedby={@accessible.description_id}
    >
      {@text}
    </.dynamic_tag><.accessible_description :if={@text} accessible={@accessible} />
    """
  end

  @doc """
  Renders a `text` element as a paragraph.

  The text's `"style"` is drawn as a class beside `riddler-text`:
  `riddler-text-caption` for `"caption"`, and `riddler-text-body` for
  `"body"`, for no style and for a style riddler does not offer, since a
  text with no style is body.
  """
  attr(:element, :map,
    required: true,
    doc:
      "A `text` element of the answer: its `\"key\"` and `\"text\"` and, where present, `\"style\"`."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the paragraph's own.")

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec text(map()) :: Phoenix.LiveView.Rendered.t()
  def text(assigns) do
    assigns =
      assign(assigns,
        style_class: text_style_class(assigns.element["style"]),
        accessible: accessible(assigns.element, assigns.id_prefix)
      )

    ~H"""
    <p
      class={["riddler-text", @style_class | List.wrap(@class)]}
      data-riddler-element="text"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      aria-describedby={@accessible.description_id}
    >
      {@element["text"]}
    </p><.accessible_description accessible={@accessible} />
    """
  end

  @doc """
  Renders an `image` element as an `<img>`.

  The image's `"src"` is drawn as riddler presents it: riddler presents only
  the URLs its rule admits, and the package checks none again. Its `"alt"`
  is always drawn, so a visitor who cannot see the image is told what it
  shows; an empty `"alt"` marks the image decorative and is drawn `alt=""`,
  which tells such a visitor nothing. Its `"size"` and `"fit"`, hints a
  renderer owns, are carried as `data-riddler-size` and `data-riddler-fit`
  where they are strings, and are drawn no differently.

  An image with no `"src"` renders nothing; riddler presents none.
  """
  attr(:element, :map,
    required: true,
    doc:
      "An `image` element of the answer: its `\"key\"`, `\"src\"` and `\"alt\"` and, where present, `\"size\"` and `\"fit\"`."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the image's own.")

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec image(map()) :: Phoenix.LiveView.Rendered.t()
  def image(assigns) do
    element = assigns.element

    assigns =
      assign(assigns,
        src: present_text(element["src"]),
        alt: if(is_binary(element["alt"]), do: element["alt"], else: ""),
        size: present_text(element["size"]),
        fit: present_text(element["fit"]),
        accessible: accessible(element, assigns.id_prefix)
      )

    ~H"""
    <img
      :if={@src}
      src={@src}
      alt={@alt}
      class={["riddler-image" | List.wrap(@class)]}
      data-riddler-element="image"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      data-riddler-size={@size}
      data-riddler-fit={@fit}
      aria-label={@accessible.label}
      aria-describedby={@accessible.description_id}
    /><.accessible_description :if={@src} accessible={@accessible} />
    """
  end

  @doc """
  Renders a `divider` element as an `<hr>`, a rule between the elements
  before and after it.
  """
  attr(:element, :map,
    required: true,
    doc: "A `divider` element of the answer: its `\"key\"`."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the rule's own.")

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec divider(map()) :: Phoenix.LiveView.Rendered.t()
  def divider(assigns) do
    assigns = assign(assigns, accessible: accessible(assigns.element, assigns.id_prefix))

    ~H"""
    <hr
      class={["riddler-divider" | List.wrap(@class)]}
      data-riddler-element="divider"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      aria-label={@accessible.label}
      aria-describedby={@accessible.description_id}
    /><.accessible_description accessible={@accessible} />
    """
  end

  @doc """
  Renders a `link` element as an `<a href>` whose text is its `"label"`.

  A link is a plain navigation: it submits no form, carries no outcome and
  pushes no event, and riddler never lists it among the `"outcomes"` of the
  moves. Following it is the browser's navigation, of which the host hears
  nothing. The `"href"` is drawn as riddler presents it: riddler presents
  only the URLs its rule admits, and the package checks none again. The
  link's `"style"`, a hint a renderer owns, is carried as
  `data-riddler-style` where it is a string, and drawn no differently.

  A link whose label is blank, or that has no `"href"`, renders nothing: a
  link with no text is read out as a bare link.
  """
  attr(:element, :map,
    required: true,
    doc:
      "A `link` element of the answer: its `\"key\"`, `\"label\"` and `\"href\"` and, where present, `\"style\"`."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the link's own.")

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec link(map()) :: Phoenix.LiveView.Rendered.t()
  def link(assigns) do
    element = assigns.element

    assigns =
      assign(assigns,
        href: present_text(element["href"]),
        label: present_text(element["label"]),
        style: present_text(element["style"]),
        accessible: accessible(element, assigns.id_prefix)
      )

    ~H"""
    <a
      :if={@href && @label}
      href={@href}
      class={["riddler-link" | List.wrap(@class)]}
      data-riddler-element="link"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      data-riddler-style={@style}
      aria-label={@accessible.label}
      aria-describedby={@accessible.description_id}
    >
      {@label}
    </a><.accessible_description :if={@href && @label} accessible={@accessible} />
    """
  end

  @doc """
  Renders a `text_question` element as a labelled text input.

  The question's `"label"` is the input's `<label>`. Its `"help"`, when it
  has one, is a paragraph the input names as its description. The input
  carries the question's `"placeholder"`, and `required` where the question
  is required. The value the answer presents for the question, a response
  the visitor already gave or its prefill or default, is the input's
  `value`; a presented value that is not text or a number is not drawn.

  The `"format"` picks the input's `type`: `email` for `"email"`, `tel` for
  `"phone"`, `date` for `"date"`, `time` for `"time"`, `datetime-local` for
  `"datetime"` where the host passes a `time_zone`, and `text` for every
  other format and for none, `"datetime"` without a `time_zone` among them.
  The "A datetime question and the visitor's time zone" section below says
  how a datetime-local input is drawn. A date or time input
  carries the question's `"min"` and `"max"` as riddler presents them, which
  admission holds to the format's shape, the shape the browser's own bounds
  take. A time input moves by the minute, the browser's default, unless the
  presented value or a bound carries seconds, when it carries `step="1"` and
  moves by the second; never by a fraction of one. The values those inputs
  submit, `YYYY-MM-DD` for a date and `HH:MM`, or `HH:MM:SS` where the input
  moves by the second, for a time, are riddler's shapes for those formats as
  submitted, so a host passes them on unchanged. The browser does not hold a
  date to four digits of year, and riddler refuses a year it cannot read as
  `response.format`. Every other input carries no `pattern`, `min` or `max`,
  so the browser is not asked to check the format: riddler does.

  The question's `"style"`, a hint, picks how the field is drawn where the
  package draws that hint for the question's format:

    * `"multiline"`, under no format or `"pattern"`, is a `<textarea>` holding
      the presented value;
    * `"slider"`, under `"integer"` or `"number"` where `"min"` and `"max"` are
      both numbers, is an `<input type="range">` carrying them and the
      question's `"step"`; a range input has no empty value, so it submits
      the value it shows, its midpoint rounded to the step where the
      visitor moved nothing;
    * `"stepper"`, under `"integer"` or `"number"`, is an
      `<input type="number">` carrying the numeric `"min"` and `"max"` it has
      and the question's `"step"`.

  The browser steps a range or a number input from its `min`, so under
  `"integer"` a slider or a stepper is drawn only where every numeric bound
  is a whole number, an integer or a float with no fractional part: from a
  bound such as `0.5` it would offer only values riddler refuses as
  `response.format`, and a range input always submits one. A slider or a
  stepper with a bound that is not whole is drawn as the question with no
  style.

  A slider or a stepper with no `"step"` moves by one under `"integer"`, the
  browser's default, and by any amount under `"number"`, `step="any"`.
  riddler does not read the step when it validates, so the step the browser
  holds the visitor to is the only one. Any other style, and a style under a
  format it is not drawn for, is drawn as the question with no style: a
  renderer that does not draw a hint loses nothing. A style that is a
  non-blank string is carried as `data-riddler-style` either way.

  The browser's own checks for the input's `type`, its bounds and step and
  for `required` still run, and can stop a submit with the browser's own
  message; a host that wants none of them draws the form itself and adds
  `novalidate` to it.

  Given `findings`, the question draws those whose `element_key` is its
  `"key"` after the input, names them in the input's description ahead of
  the help, and marks the input `aria-invalid="true"`; the module's
  "Findings" section says what text each shows.

  The input's `id` is derived from `id_prefix` and the question's `"key"`,
  and its `name` is the key unless the host passes one.

  ## A datetime question and the visitor's time zone

  riddler's `"datetime"` is an instant: a date and a time joined by `T`,
  then `Z` or an offset `+HH:MM` or `-HH:MM`. The browser's
  `<input type="datetime-local">` takes and submits a wall time with no
  offset. Where the host passes `time_zone`, the visitor's time zone as a
  name its configured `Calendar.TimeZoneDatabase` resolves, such as
  `"America/Denver"`, the question is drawn as a datetime-local input, and
  its presented `"value"`, `"min"` and `"max"` are drawn as the wall times
  they are in that zone, `YYYY-MM-DDTHH:MM`, or `YYYY-MM-DDTHH:MM:SS` where
  the presented text carries seconds. The input carries `step="1"` and
  moves by the second where any of them carries seconds. A presented value
  or bound not in riddler's datetime shape, or whose wall time in the zone
  falls outside the four-digit years the input takes, is not drawn.

  What the input submits is a wall time with no offset, which riddler
  refuses as `response.format`; `RiddlerLiveView.Journey` adds the offset
  before it hands the submit on, as its moduledoc's "A submit" section says.
  A host that draws a datetime question itself, with this component, adds
  the offset itself.

  With no `time_zone`, or one the host's database does not resolve (Elixir's
  default database knows only `"Etc/UTC"`), a datetime question is drawn as
  a plain text input, with no bounds, and the visitor types the instant in
  riddler's shape.
  """
  attr(:element, :map,
    required: true,
    doc:
      "A `text_question` element of the answer: its `\"key\"`, `\"label\"` and, where present, `\"help\"`, `\"placeholder\"`, `\"required\"`, `\"format\"`, `\"min\"`, `\"max\"`, `\"style\"`, `\"step\"` and `\"value\"`."
  )

  attr(:time_zone, :string,
    default: nil,
    doc:
      "The visitor's time zone, a name the host's `Calendar.TimeZoneDatabase` resolves; a `\"datetime\"` question is drawn as a datetime-local input in it. A plain text input when nil."
  )

  attr(:name, :string, default: nil, doc: "The input's `name`; the element's `\"key\"` when nil.")

  attr(:class, :any, default: nil, doc: "Classes added to the question's own.")

  attr(:findings, :list,
    default: [],
    doc:
      "The findings of a refused submit, `Riddler.Finding` structs or their wire form; the question draws those whose `element_key` is its `\"key\"`."
  )

  attr(:finding_text, :map,
    default: %{},
    doc:
      "The text drawn, by finding code, for a finding whose author wrote no message, in place of the package's own."
  )

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec text_question(map()) :: Phoenix.LiveView.Rendered.t()
  def text_question(assigns) do
    key = assigns.element["key"]
    prefix = assigns.id_prefix
    help = present_text(assigns.element["help"])
    findings = element_findings(assigns, key)

    element = assigns.element
    zone = LocalTime.zone(assigns.time_zone)
    drawn_as = text_drawn_as(element, zone)
    accessible = accessible(element, prefix)

    assigns =
      assign(assigns,
        input_id: input_id(prefix, key),
        input_name: assigns.name || key,
        drawn_as: drawn_as,
        input_type: input_type(drawn_as, element["format"]),
        bounds: text_bounds(drawn_as, element, zone),
        style: present_text(element["style"]),
        value: text_value(drawn_as, element["value"], zone),
        help: help,
        help_id: help_id(prefix, key),
        drawn_findings: findings,
        invalid: invalid(findings),
        accessible: accessible,
        described_by:
          described_by(findings, [help && help_id(prefix, key), accessible.description_id])
      )

    ~H"""
    <div
      class={["riddler-text-question" | List.wrap(@class)]}
      data-riddler-element="text_question"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      data-riddler-style={@style}
    >
      <label for={@input_id} class="riddler-label" data-riddler-label>{@element["label"]}</label>
      <textarea
        :if={@drawn_as == :multiline}
        id={@input_id}
        name={@input_name}
        placeholder={@element["placeholder"]}
        required={@element["required"] == true}
        aria-label={@accessible.label}
        aria-invalid={@invalid}
        aria-describedby={@described_by}
        class="riddler-input riddler-textarea"
        data-riddler-input
      >{textarea_value(@value)}</textarea>
      <input
        :if={@drawn_as != :multiline}
        type={@input_type}
        id={@input_id}
        name={@input_name}
        value={@value}
        min={@bounds.min}
        max={@bounds.max}
        step={@bounds.step}
        placeholder={@element["placeholder"]}
        required={@element["required"] == true}
        aria-label={@accessible.label}
        aria-invalid={@invalid}
        aria-describedby={@described_by}
        class="riddler-input"
        data-riddler-input
      />
      <.finding_list findings={@drawn_findings} />
      <p :if={@help} id={@help_id} class="riddler-help" data-riddler-help>{@help}</p><.accessible_description accessible={
        @accessible
      } />
    </div>
    """
  end

  @doc """
  Renders a `secret_question` element as a labelled password input that
  never carries a value.

  The input has no `value` attribute, whatever the element carries, and sets
  `autocomplete="off"`, so nothing the visitor typed is drawn back into the
  page or offered again by the browser. riddler presents no value for a
  secret question, only `"held"`; where `"held"` is `true` a paragraph says
  a value is held, and the input names it as part of its description.

  The input carries `required` where the question is required and no value
  is held: a held value already satisfies `required` in riddler's
  validation. The question's `"help"`, when it has one, is a paragraph the
  input names as its description too.

  Given `findings`, the question draws those whose `element_key` is its
  `"key"` after the input, names them in the input's description ahead of
  what is held and the help, and marks the input `aria-invalid="true"`. No
  finding carries the response, and a finding's `"message"` is not drawn.

  The input's `id` is derived from `id_prefix` and the question's `"key"`.
  Its `name` is `riddler-password[` and the key and `]` unless the host
  passes one, so the submitted params carry the value under
  `"riddler-password"`, keyed by the question's key. LiveView logs the
  params of every event at the `:debug` level after Phoenix's
  `:filter_parameters`, whose default filters each parameter whose name
  contains `password`; the name keeps the value out of that log line
  wherever the host keeps that default. A host that passes its own `name`
  keeps the value out of the log itself.
  """
  attr(:element, :map,
    required: true,
    doc:
      "A `secret_question` element of the answer: its `\"key\"`, `\"label\"` and `\"held\"` and, where present, `\"help\"` and `\"required\"`."
  )

  attr(:name, :string,
    default: nil,
    doc: "The input's `name`; `riddler-password[` and the element's `\"key\"` and `]` when nil."
  )

  attr(:held_text, :string,
    default: "A value is held.",
    doc: "The text shown where a value is held."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the question's own.")

  attr(:findings, :list,
    default: [],
    doc:
      "The findings of a refused submit, `Riddler.Finding` structs or their wire form; the question draws those whose `element_key` is its `\"key\"`."
  )

  attr(:finding_text, :map,
    default: %{},
    doc:
      "The text drawn, by finding code, for a finding whose author wrote no message, in place of the package's own."
  )

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec secret_question(map()) :: Phoenix.LiveView.Rendered.t()
  def secret_question(assigns) do
    key = assigns.element["key"]
    prefix = assigns.id_prefix
    held = assigns.element["held"] == true
    help = present_text(assigns.element["help"])
    findings = element_findings(assigns, key)
    accessible = accessible(assigns.element, prefix)

    assigns =
      assign(assigns,
        input_id: input_id(prefix, key),
        input_name: assigns.name || "riddler-password[#{key}]",
        held: held,
        held_id: held_id(prefix, key),
        help: help,
        help_id: help_id(prefix, key),
        required: assigns.element["required"] == true and not held,
        drawn_findings: findings,
        invalid: invalid(findings),
        accessible: accessible,
        described_by:
          described_by(findings, [
            held && held_id(prefix, key),
            help && help_id(prefix, key),
            accessible.description_id
          ])
      )

    ~H"""
    <div
      class={["riddler-secret-question" | List.wrap(@class)]}
      data-riddler-element="secret_question"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
    >
      <label for={@input_id} class="riddler-label" data-riddler-label>{@element["label"]}</label>
      <input
        type="password"
        id={@input_id}
        name={@input_name}
        autocomplete="off"
        required={@required}
        aria-label={@accessible.label}
        aria-invalid={@invalid}
        aria-describedby={@described_by}
        class="riddler-input"
        data-riddler-input
      />
      <.finding_list findings={@drawn_findings} />
      <p :if={@held} id={@held_id} class="riddler-held" data-riddler-held>{@held_text}</p>
      <p :if={@help} id={@help_id} class="riddler-help" data-riddler-help>{@help}</p><.accessible_description accessible={
        @accessible
      } />
    </div>
    """
  end

  @doc """
  Renders a `choice_question` element as a fieldset of options whose legend
  is the question's `"label"`.

  The question's `"select"` fixes what the visitor picks: one option under
  `"one"`, any number under `"many"`. Its `"style"` picks how the options are
  drawn, from the hints riddler names:

    * under `"one"`, `"radio"` draws a radio button per option and
      `"dropdown"` a `<select>` that opens on an empty option, which
      submits an empty value where the visitor chooses none;
    * under `"many"`, `"checkboxes"` draws a checkbox per option and
      `"list"` a `<select multiple>`;
    * `"chips"`, under either, draws the radio buttons or checkboxes, each
      option's `<div>` carrying the class `riddler-chip` beside
      `riddler-option` for a host's stylesheet to draw as a chip;
    * no style, or a style the package does not draw, draws radio buttons
      under `"one"` and checkboxes under `"many"`.

  A style that is a non-blank string is carried as the fieldset's
  `data-riddler-style`.

  Where `"searchable"` is `true` under `"one"`, whatever the style, the
  options are drawn as a text input bound by its `list` to a `<datalist>`
  of the options, so the browser offers the options that match what the
  visitor types; the input is labelled by the legend and submits the value
  typed or picked, which riddler checks is an option's. A datalist is the
  browser's own filter and needs no script. Under `"many"` a datalist cannot
  pick more than one value, so the options are drawn as without the hint.
  Either way the fieldset carries `data-riddler-searchable="true"`. The
  input shows and submits an option's `"value"`, which some browsers list
  beside its label and others in place of it, so a searchable question
  reads best where its values are words a visitor would type.

  An option's `"description"`, a line riddler presents under the option's
  label, is drawn with an `id` derived from the option's: beside a radio
  button or a checkbox, a paragraph after its label, named in that input's
  `aria-describedby` after its findings; beside a `<select>` or a datalist,
  whose options can hold no markup, a description list after the control,
  each option's label and description, the `<option>` naming its
  description in its `aria-describedby`. Browsers do not expose an
  option's description inside an open `<select>` or datalist, so there the
  list after the control is what a visitor reads.

  Each option's `"label"` is what the visitor reads and its `"value"` is
  what the input submits. The value the answer presents for the question, a
  response the visitor already gave or its prefill or default, is drawn
  chosen: under `"one"` the option whose value it is, under `"many"` every
  option whose value is in its list. A presented value of another shape
  chooses nothing.

  Under `"one"` the inputs carry `required` where the question is required.
  Under `"many"` nothing is marked `required`, since a required checkbox is
  one that must itself be ticked; the bounds riddler reads under `"many"`,
  `"min_selections"` and `"max_selections"`, are carried as the fieldset's
  `data-riddler-min-selections` and `data-riddler-max-selections` and are
  not enforced in the browser: riddler validates what the visitor submits
  against them.

  The question's `"help"`, when it has one, is a paragraph the fieldset
  names as its description. Each option input's `id` is derived from
  `id_prefix`, the question's `"key"` and the option's `"value"`, a
  `<select>`'s from the prefix and the key alone, and the `name` is the
  key unless the host passes one; under `"many"` the name ends in `[]`, so
  the submitted params carry a list.

  Given `findings`, the question draws those whose `element_key` is its
  `"key"` after its options, names them in the fieldset's description ahead
  of the help, and marks each option input, or the `<select>`,
  `aria-invalid="true"` and names them in its description too.
  """
  attr(:element, :map,
    required: true,
    doc:
      "A `choice_question` element of the answer: its `\"key\"`, `\"label\"`, `\"select\"` and `\"answer_options\"`, each a `\"value\"` and a `\"label\"` and, where present, a `\"description\"`, and, where present, `\"help\"`, `\"required\"`, `\"style\"`, `\"searchable\"`, `\"min_selections\"`, `\"max_selections\"` and `\"value\"`."
  )

  attr(:name, :string,
    default: nil,
    doc: "The inputs' `name`; the element's `\"key\"` when nil, with `[]` added under `\"many\"`."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the question's own.")

  attr(:findings, :list,
    default: [],
    doc:
      "The findings of a refused submit, `Riddler.Finding` structs or their wire form; the question draws those whose `element_key` is its `\"key\"`."
  )

  attr(:finding_text, :map,
    default: %{},
    doc:
      "The text drawn, by finding code, for a finding whose author wrote no message, in place of the package's own."
  )

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec choice_question(map()) :: Phoenix.LiveView.Rendered.t()
  def choice_question(assigns) do
    element = assigns.element
    key = element["key"]
    prefix = assigns.id_prefix
    many = element["select"] == "many"
    help = present_text(element["help"])
    chosen = chosen_values(element["value"], many)
    findings = element_findings(assigns, key)

    finding_ids = described_by(findings, [])

    options = choice_options(element["answer_options"], {prefix, key}, chosen, finding_ids)
    searchable = element["searchable"] == true
    drawn_as = choice_drawn_as(element["style"], many, searchable)
    accessible = accessible(element, prefix)

    described_by =
      described_by(findings, [help && help_id(prefix, key), accessible.description_id])

    assigns =
      assign(assigns,
        options: options,
        many: many,
        drawn_as: drawn_as,
        chips: drawn_as == :inputs and element["style"] == "chips",
        style: present_text(element["style"]),
        searchable: if(searchable, do: "true"),
        legend_id: legend_id(prefix, key),
        select_id: input_id(prefix, key),
        datalist_id: input_id(prefix, key) <> "-options",
        selected: List.first(chosen),
        descriptions: Enum.filter(options, & &1.description),
        input_name: choice_name(assigns.name || key, many),
        required: not many and element["required"] == true,
        min_selections: many && selection_bound(element["min_selections"]),
        max_selections: many && selection_bound(element["max_selections"]),
        help: help,
        help_id: help_id(prefix, key),
        drawn_findings: findings,
        invalid: invalid(findings),
        accessible: accessible,
        control_labelled_by: if(accessible.label, do: nil, else: legend_id(prefix, key)),
        described_by: described_by
      )

    ~H"""
    <fieldset
      class={["riddler-choice-question" | List.wrap(@class)]}
      data-riddler-element="choice_question"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      data-riddler-select={if(@many, do: "many", else: "one")}
      data-riddler-min-selections={@min_selections}
      data-riddler-max-selections={@max_selections}
      data-riddler-style={@style}
      data-riddler-searchable={@searchable}
      aria-label={@accessible.label}
      aria-describedby={@described_by}
    >
      <legend id={@legend_id} class="riddler-legend" data-riddler-legend>{@element["label"]}</legend>
      <div
        :for={option <- @options}
        :if={@drawn_as == :inputs}
        class={if(@chips, do: "riddler-option riddler-chip", else: "riddler-option")}
        data-riddler-option={option.value}
      >
        <input
          type={if(@many, do: "checkbox", else: "radio")}
          id={option.id}
          name={@input_name}
          value={option.value}
          checked={option.chosen}
          required={@required}
          aria-invalid={@invalid}
          aria-describedby={option.described_by}
          class="riddler-input"
          data-riddler-input
        />
        <label for={option.id} class="riddler-label" data-riddler-label>{option.label}</label>
        <p
          :if={option.description}
          id={option.description_id}
          class="riddler-option-description"
          data-riddler-option-description={option.value}
        >
          {option.description}
        </p>
      </div>
      <input
        :if={@drawn_as == :search}
        type="text"
        id={@select_id}
        name={@input_name}
        value={@selected}
        list={@datalist_id}
        autocomplete="off"
        required={@required}
        aria-label={@accessible.label}
        aria-invalid={@invalid}
        aria-describedby={@described_by}
        aria-labelledby={@control_labelled_by}
        class="riddler-input riddler-search"
        data-riddler-input
      />
      <datalist :if={@drawn_as == :search} id={@datalist_id} class="riddler-options">
        <option
          :for={option <- @options}
          value={option.value}
          aria-describedby={option.description_id}
          class="riddler-option"
          data-riddler-option={option.value}
        >
          {option.label}
        </option>
      </datalist>
      <select
        :if={@drawn_as == :select}
        id={@select_id}
        name={@input_name}
        multiple={@many}
        required={@required}
        aria-label={@accessible.label}
        aria-invalid={@invalid}
        aria-describedby={@described_by}
        aria-labelledby={@control_labelled_by}
        class="riddler-select"
        data-riddler-input
      >
        <option :if={not @many} value=""></option>
        <option
          :for={option <- @options}
          value={option.value}
          selected={option.chosen}
          class="riddler-option"
          data-riddler-option={option.value}
          aria-describedby={option.description_id}
        >
          {option.label}
        </option>
      </select>
      <dl
        :if={@drawn_as != :inputs and @descriptions != []}
        class="riddler-option-descriptions"
        data-riddler-option-descriptions
      >
        <%= for option <- @descriptions do %>
          <dt class="riddler-option-label">{option.label}</dt>
          <dd
            id={option.description_id}
            class="riddler-option-description"
            data-riddler-option-description={option.value}
          >
            {option.description}
          </dd>
        <% end %>
      </dl>
      <.finding_list findings={@drawn_findings} />
      <p :if={@help} id={@help_id} class="riddler-help" data-riddler-help>{@help}</p><.accessible_description accessible={
        @accessible
      } />
    </fieldset>
    """
  end

  @doc """
  Renders a `boolean_question` element as a lone labelled checkbox.

  The question's `"label"` is the checkbox's `<label>`, and the checkbox
  submits `"true"` when it is ticked; an unticked checkbox submits nothing.
  It is drawn ticked where the answer presents `true` for the question.
  riddler validates a boolean question's response as `true` or `false`, so
  the code that hands the submit to riddler turns the submitted `"true"`
  into `true` and an absent one into `false` first, as
  `RiddlerLiveView.Journey` does.

  The checkbox carries `required` where the question is required: riddler
  reads a required boolean question as one whose response must be `true`,
  which is what `required` asks of a checkbox. The question's `"help"`, when
  it has one, is a paragraph the checkbox names as its description.

  Given `findings`, the question draws those whose `element_key` is its
  `"key"` after the label, names them in the checkbox's description ahead
  of the help, and marks the checkbox `aria-invalid="true"`.

  The checkbox's `id` is derived from `id_prefix` and the question's
  `"key"`, and its `name` is the key unless the host passes one.
  """
  attr(:element, :map,
    required: true,
    doc:
      "A `boolean_question` element of the answer: its `\"key\"` and `\"label\"` and, where present, `\"help\"`, `\"required\"` and `\"value\"`."
  )

  attr(:name, :string,
    default: nil,
    doc: "The checkbox's `name`; the element's `\"key\"` when nil."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the question's own.")

  attr(:findings, :list,
    default: [],
    doc:
      "The findings of a refused submit, `Riddler.Finding` structs or their wire form; the question draws those whose `element_key` is its `\"key\"`."
  )

  attr(:finding_text, :map,
    default: %{},
    doc:
      "The text drawn, by finding code, for a finding whose author wrote no message, in place of the package's own."
  )

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec boolean_question(map()) :: Phoenix.LiveView.Rendered.t()
  def boolean_question(assigns) do
    key = assigns.element["key"]
    prefix = assigns.id_prefix
    help = present_text(assigns.element["help"])
    findings = element_findings(assigns, key)
    accessible = accessible(assigns.element, prefix)

    assigns =
      assign(assigns,
        input_id: input_id(prefix, key),
        input_name: assigns.name || key,
        checked: assigns.element["value"] == true,
        required: assigns.element["required"] == true,
        help: help,
        help_id: help_id(prefix, key),
        drawn_findings: findings,
        invalid: invalid(findings),
        accessible: accessible,
        described_by:
          described_by(findings, [help && help_id(prefix, key), accessible.description_id])
      )

    ~H"""
    <div
      class={["riddler-boolean-question" | List.wrap(@class)]}
      data-riddler-element="boolean_question"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
    >
      <input
        type="checkbox"
        id={@input_id}
        name={@input_name}
        value="true"
        checked={@checked}
        required={@required}
        aria-label={@accessible.label}
        aria-invalid={@invalid}
        aria-describedby={@described_by}
        class="riddler-input"
        data-riddler-input
      />
      <label for={@input_id} class="riddler-label" data-riddler-label>{@element["label"]}</label>
      <.finding_list findings={@drawn_findings} />
      <p :if={@help} id={@help_id} class="riddler-help" data-riddler-help>{@help}</p><.accessible_description accessible={
        @accessible
      } />
    </div>
    """
  end

  @doc """
  Renders a `button` element as a submit button that raises its outcome.

  The button is drawn only where the answer's `"moves"` lists its
  `"outcome"` among `"outcomes"`: a client reads what it may submit from the
  moves, never from the elements, so a button whose outcome the moves do not
  list is not drawn. Drawn, it is a `<button type="submit">` whose text is
  the button's `"label"` and whose `name` and `value` are `"outcome"` and the
  button's outcome, so the form it submits carries the outcome under the key
  riddler's submit names.

  A button whose `"validates"` is `false` does not validate the screen it
  submits: it carries `formnovalidate`, so the browser's own checks do not
  stop the press, and `data-riddler-validates="false"`. Every other button
  carries `data-riddler-validates="true"`, riddler's default. The attribute
  is a hook for a host's stylesheet, tests and client scripts, not the
  server's source: a form submit carries only the pressed button's `name`
  and `value`. The submit names the outcome, not the button's key: in a
  document riddler validates, no two buttons a screen shows together raise
  one outcome, so the host finds the pressed button, and whether it
  validates, by its outcome. The button's `"style"`, a string from the open
  set riddler leaves to a renderer, is carried as `data-riddler-style` and
  drawn no differently.

  The submitted outcome comes from the page and a visitor can change it, so
  the host checks it is among the `"outcomes"` of the moves it presented
  before it acts on it, as `Riddler.Journey.decode_submit/1` says.

  Given `blocked_by`, the `id` of the notice `elements/1` draws for a screen
  it cannot draw in full, the button is drawn `disabled`, names the notice
  in its `aria-describedby` and carries `data-riddler-blocked`.
  """
  attr(:element, :map,
    required: true,
    doc:
      "A `button` element of the answer: its `\"key\"`, `\"label\"` and `\"outcome\"` and, where present, `\"validates\"` and `\"style\"`."
  )

  attr(:moves, :map,
    required: true,
    doc: "The answer's `\"moves\"`: its `\"outcomes\"` and `\"back\"`."
  )

  attr(:blocked_by, :string,
    default: nil,
    doc:
      "The `id` of a notice saying why the screen cannot be submitted; given one, the button is drawn disabled and names it."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the button's own.")

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  @spec button(map()) :: Phoenix.LiveView.Rendered.t()
  def button(assigns) do
    outcome = assigns.element["outcome"]
    style = assigns.element["style"]
    accessible = accessible(assigns.element, assigns.id_prefix)

    assigns =
      assign(assigns,
        shown: is_binary(outcome) and outcome in List.wrap(assigns.moves["outcomes"]),
        validates: assigns.element["validates"] != false,
        style: if(is_binary(style), do: style),
        accessible: accessible,
        described_by: join_ids([assigns.blocked_by, accessible.description_id])
      )

    ~H"""
    <button
      :if={@shown}
      type="submit"
      name="outcome"
      value={@element["outcome"]}
      formnovalidate={not @validates}
      disabled={@blocked_by != nil}
      aria-label={@accessible.label}
      aria-describedby={@described_by}
      data-riddler-blocked={@blocked_by}
      class={["riddler-button" | List.wrap(@class)]}
      data-riddler-element="button"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      data-riddler-outcome={@element["outcome"]}
      data-riddler-validates={to_string(@validates)}
      data-riddler-style={@style}
    >
      {@element["label"]}
    </button><.accessible_description :if={@shown} accessible={@accessible} />
    """
  end

  @doc """
  Renders a `group` element: its elements, one after another, under its
  title.

  A group whose `"title"` is a non-blank string is a `<fieldset>` that opens
  on a `<legend>` carrying the title, so the title names the run of elements
  it heads. A group with no title, or a blank one, is a `<div>`, which adds
  no role. Its `"style"`, where it carries one, is drawn as
  `data-riddler-style`, a hint a host's stylesheet may read (riddler names
  `card` and `plain`); the package draws every style the same.

  Its elements are drawn inside it in the order the answer gives them, each
  through the component for its kind, as `elements/1` draws a screen's, a
  group or a row among them. Nothing reorders them, so the order a visitor
  reads them in and reaches their controls in is the answer's.

  An accessible label is drawn as the `<fieldset>`'s `aria-label`; a `<div>`
  takes no name, so an untitled group draws none. An accessible description
  is drawn and named either way, as the module's "Accessible label and
  description" section says.

  Raises `ArgumentError` for a component map `elements/1` refuses.
  """
  attr(:element, :map,
    required: true,
    doc:
      "A `group` element of the answer: its `\"key\"` and `\"elements\"` and, where present, `\"title\"` and `\"style\"`."
  )

  attr(:moves, :map,
    required: true,
    doc: "The answer's `\"moves\"`: which buttons among its elements are drawn."
  )

  attr(:components, :map,
    default: %{},
    doc:
      "The component map: for each of the host's own element types, the host's function component that draws it."
  )

  attr(:findings, :list,
    default: [],
    doc:
      "The findings of a refused submit, `Riddler.Finding` structs or their wire form, passed to every question among its elements."
  )

  attr(:finding_text, :map,
    default: %{},
    doc:
      "The text drawn, by finding code, for a finding whose author wrote no message, passed to every question among its elements."
  )

  attr(:time_zone, :string,
    default: nil,
    doc:
      "The visitor's time zone, passed to every text question among its elements, as `text_question/1` describes it."
  )

  attr(:blocked_by, :string,
    default: nil,
    doc:
      "The `id` of a notice saying why the screen cannot be submitted, passed to every button among its elements."
  )

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the group's own.")

  @spec group(map()) :: Phoenix.LiveView.Rendered.t()
  def group(assigns) do
    check_components!(assigns.components)
    style = assigns.element["style"]

    assigns =
      assign(assigns,
        title: present_text(assigns.element["title"]),
        style: if(is_binary(style), do: style),
        accessible: accessible(assigns.element, assigns.id_prefix)
      )

    ~H"""
    <fieldset
      :if={@title}
      class={["riddler-group" | List.wrap(@class)]}
      data-riddler-element="group"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      data-riddler-style={@style}
      aria-label={@accessible.label}
      aria-describedby={@accessible.description_id}
    >
      <legend class="riddler-legend" data-riddler-legend>{@title}</legend>
      <.children
        elements={children_of(@element)}
        components={@components}
        moves={@moves}
        findings={@findings}
        finding_text={@finding_text}
        time_zone={@time_zone}
        blocked_by={@blocked_by}
        id_prefix={@id_prefix}
      />
    </fieldset><div
      :if={!@title}
      class={["riddler-group" | List.wrap(@class)]}
      data-riddler-element="group"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      data-riddler-style={@style}
      aria-describedby={@accessible.description_id}
    >
      <.children
        elements={children_of(@element)}
        components={@components}
        moves={@moves}
        findings={@findings}
        finding_text={@finding_text}
        time_zone={@time_zone}
        blocked_by={@blocked_by}
        id_prefix={@id_prefix}
      />
    </div><.accessible_description accessible={@accessible} />
    """
  end

  @doc """
  Renders a `row` element: a `<div>` holding its elements, which a host's
  stylesheet may set side by side.

  The row adds no role and no name: it is an arrangement, and a visitor
  reads its elements as if they stood one after another. Its `"align"` and
  `"justify"`, where it carries them, are drawn as `data-riddler-align` and
  `data-riddler-justify`, and each element of the row that carries a
  `"weight"` draws it as `data-riddler-weight` on its own markup; each is
  a hint for a stylesheet, the host's own or the package's opt-in
  `priv/static/riddler_live_view.css`, and the markup is the same either
  way.

  Its elements are drawn inside it in the order the answer gives them, each
  through the component for its kind, as `elements/1` draws a screen's.
  Nothing reorders them, so the order a visitor reads them in and reaches
  their controls in is the answer's, however the host's stylesheet lays
  them out.

  A `<div>` takes no name, so a row draws no `aria-label`. An accessible
  description is drawn and named, as the module's "Accessible label and
  description" section says.

  Raises `ArgumentError` for a component map `elements/1` refuses.
  """
  attr(:element, :map,
    required: true,
    doc:
      "A `row` element of the answer: its `\"key\"` and `\"elements\"` and, where present, `\"align\"` and `\"justify\"`."
  )

  attr(:moves, :map,
    required: true,
    doc: "The answer's `\"moves\"`: which buttons among its elements are drawn."
  )

  attr(:components, :map,
    default: %{},
    doc:
      "The component map: for each of the host's own element types, the host's function component that draws it."
  )

  attr(:findings, :list,
    default: [],
    doc:
      "The findings of a refused submit, `Riddler.Finding` structs or their wire form, passed to every question among its elements."
  )

  attr(:finding_text, :map,
    default: %{},
    doc:
      "The text drawn, by finding code, for a finding whose author wrote no message, passed to every question among its elements."
  )

  attr(:time_zone, :string,
    default: nil,
    doc:
      "The visitor's time zone, passed to every text question among its elements, as `text_question/1` describes it."
  )

  attr(:blocked_by, :string,
    default: nil,
    doc:
      "The `id` of a notice saying why the screen cannot be submitted, passed to every button among its elements."
  )

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the row's own.")

  @spec row(map()) :: Phoenix.LiveView.Rendered.t()
  def row(assigns) do
    check_components!(assigns.components)
    align = assigns.element["align"]
    justify = assigns.element["justify"]

    assigns =
      assign(assigns,
        align: if(is_binary(align), do: align),
        justify: if(is_binary(justify), do: justify),
        accessible: accessible(assigns.element, assigns.id_prefix)
      )

    ~H"""
    <div
      class={["riddler-row" | List.wrap(@class)]}
      data-riddler-element="row"
      data-riddler-key={@element["key"]}
      data-riddler-weight={weight(@element)}
      data-riddler-align={@align}
      data-riddler-justify={@justify}
      aria-describedby={@accessible.description_id}
    >
      <.children
        elements={children_of(@element)}
        components={@components}
        moves={@moves}
        findings={@findings}
        finding_text={@finding_text}
        time_zone={@time_zone}
        blocked_by={@blocked_by}
        id_prefix={@id_prefix}
      />
    </div><.accessible_description accessible={@accessible} />
    """
  end

  # A group's or a row's elements, each beside the key LiveView tracks it
  # by, as `elements/1` keys a screen's: a re-present that reveals or hides
  # an element inside a container draws only what changed there.
  attr(:elements, :list, required: true)
  attr(:components, :map, required: true)
  attr(:moves, :map, required: true)
  attr(:findings, :list, required: true)
  attr(:finding_text, :map, required: true)
  attr(:time_zone, :string, required: true)
  attr(:blocked_by, :string, required: true)
  attr(:id_prefix, :string, required: true)

  defp children(assigns) do
    assigns = assign(assigns, items: keyed(assigns.elements))

    ~H"""
    <.element
      :for={{key, element} <- @items}
      :key={key}
      element={element}
      components={@components}
      moves={@moves}
      findings={@findings}
      finding_text={@finding_text}
      time_zone={@time_zone}
      blocked_by={@blocked_by}
      id_prefix={@id_prefix}
    />
    """
  end

  @doc """
  Draws the Back control, only where the answer's `"moves"` say `"back"` is
  `true`.

  Back is not an element of the screen and raises no outcome: it is a
  `<button type="button">` that submits no form, so nothing the visitor
  entered on the screen is validated or sent. Pressed, it pushes `event`
  with riddler's back request as its value, `"screen"`, the key of the
  screen shown, and `"back"`, `true`, with no `"outcome"`; a host's
  LiveView, or the component named by `target`, handles the event and
  passes the request on. LiveView adds the button's own `"value"`, an empty
  string, to the params, and `Riddler.Journey.decode_submit/1` drops it.
  The back request comes from the page and a visitor can send one the moves
  did not offer, so the host checks that the moves it presented say
  `"back"` is `true` before it acts on it, as
  `Riddler.Journey.decode_submit/1` says.
  """
  attr(:screen, :map,
    required: true,
    doc: "The answer's `\"screen\"`: its `\"key\"` is the back request's `\"screen\"`."
  )

  attr(:moves, :map,
    required: true,
    doc: "The answer's `\"moves\"`: its `\"outcomes\"` and `\"back\"`."
  )

  attr(:label, :string, default: "Back", doc: "The control's text.")

  attr(:event, :string, default: "back", doc: "The event the control pushes.")

  attr(:target, :any,
    default: nil,
    doc:
      "Where the event is pushed: a LiveComponent's `@myself` or a selector; the LiveView when nil."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the control's own.")

  @spec back(map()) :: Phoenix.LiveView.Rendered.t()
  def back(assigns) do
    push_opts =
      [value: %{"screen" => assigns.screen["key"], "back" => true}]
      |> then(&if(assigns.target, do: [{:target, assigns.target} | &1], else: &1))

    assigns =
      assign(assigns,
        shown: assigns.moves["back"] == true,
        push: JS.push(assigns.event, push_opts)
      )

    ~H"""
    <button
      :if={@shown}
      type="button"
      phx-click={@push}
      class={["riddler-back" | List.wrap(@class)]}
      data-riddler-back
    >
      {@label}
    </button>
    """
  end

  @doc """
  Draws every element of a screen, in the screen's order.

  Each element of the screen's `"elements"` is drawn by the component for
  its `"type"`: one of this module's for a kind the package draws, or the
  host's own for a type the component map, `components`, names. A group
  or a row is drawn by `group/1` or `row/1`, with its own elements inside
  it, drawn the same way. A host's
  component is called with exactly the assigns `element`, `moves`,
  `findings`, `finding_text`, `blocked_by` and `id_prefix`, and draws the
  element as it chooses; it is called as a function, so the defaults of any
  `attr` it declares are not applied.
  `findings` and `finding_text` pass to every question.

  An element of any other kind is not drawn. Where the screen has one, a
  notice is drawn above the elements, a status region (a paragraph with
  `role="status"`) whose text is `unknown_text`, and every button is drawn
  disabled and names the notice; `unknown_kinds/2` answers the same kinds for
  the host's submit. The module's "Elements of a kind the package does not draw" section says why.

  The notice's `id` is derived from `id_prefix` and the screen's `"key"`,
  and `id_prefix` passes to every element the package draws.

  Raises `ArgumentError` for a component map that names a kind the package
  draws, or whose value for a type is not a function of one argument: both
  are a host's wiring, never a visitor's input.
  """
  attr(:screen, :map,
    required: true,
    doc: "The answer's `\"screen\"`: its `\"key\"` and its `\"elements\"`."
  )

  attr(:moves, :map,
    required: true,
    doc: "The answer's `\"moves\"`: which buttons are drawn."
  )

  attr(:components, :map,
    default: %{},
    doc:
      "The component map: for each of the host's own element types, the host's function component that draws it."
  )

  attr(:findings, :list,
    default: [],
    doc:
      "The findings of a refused submit, `Riddler.Finding` structs or their wire form, passed to every question."
  )

  attr(:finding_text, :map,
    default: %{},
    doc:
      "The text drawn, by finding code, for a finding whose author wrote no message, passed to every question."
  )

  attr(:time_zone, :string,
    default: nil,
    doc:
      "The visitor's time zone, passed to every text question, as `text_question/1` describes it."
  )

  attr(:id_prefix, :string,
    default: "riddler",
    doc:
      "The prefix of every `id` the component derives, `\"riddler\"` unless the host passes one; two Journeys on one page each pass their own."
  )

  attr(:unknown_text, :string,
    default: @unknown_fallback,
    doc: "The notice's text, drawn where the screen has an element nothing draws."
  )

  attr(:class, :any, default: nil, doc: "Classes added to the notice's own.")

  @spec elements(map()) :: Phoenix.LiveView.Rendered.t()
  def elements(assigns) do
    %{screen: screen, components: components} = assigns
    unknown = unknown_kinds(screen, components)

    assigns =
      assign(assigns,
        items: keyed(List.wrap(screen["elements"])),
        unknown: unknown |> Enum.filter(&is_binary/1) |> Enum.join(" "),
        notice_id:
          if(unknown != [], do: screen_id(assigns.id_prefix, screen["key"]) <> "-unknown"),
        notice: present_text(assigns.unknown_text) || @unknown_fallback
      )

    ~H"""
    <p
      :if={@notice_id}
      id={@notice_id}
      role="status"
      class={["riddler-unknown" | List.wrap(@class)]}
      data-riddler-unknown={@unknown}
    >
      {@notice}
    </p>
    <.element
      :for={{key, element} <- @items}
      :key={key}
      element={element}
      components={@components}
      moves={@moves}
      findings={@findings}
      finding_text={@finding_text}
      time_zone={@time_zone}
      blocked_by={@notice_id}
      id_prefix={@id_prefix}
    />
    """
  end

  # Each element beside the key LiveView tracks it by, so that a re-present
  # which reveals or hides an element draws only the elements that changed,
  # and not every element after it. The key is the element's own `"key"`;
  # an element without a usable one, or one whose key an earlier element
  # already took, is keyed by its place instead, so no two share a key.
  defp keyed(elements) do
    {keyed, _seen} =
      elements
      |> Enum.with_index()
      |> Enum.map_reduce(MapSet.new(), fn {element, index}, seen ->
        key = unique_key(element, index, seen)
        {{key, element}, MapSet.put(seen, key)}
      end)

    keyed
  end

  defp unique_key(%{"key" => key}, index, seen) when is_binary(key) do
    if MapSet.member?(seen, key), do: {:place, index}, else: key
  end

  defp unique_key(_element, index, _seen), do: {:place, index}

  @doc """
  Answers the kinds of a screen's elements that neither the package nor the
  component map draws, each once, in the order the screen first carries
  them; `[]` where every element is drawn.

  A screen with an element of such a kind is not to be submitted: the
  module's "Elements of a kind the package does not draw" section says why.
  An element whose `"type"` is not a string is of no kind anything draws;
  it is answered as `nil`.

  Raises `ArgumentError` for a component map `elements/1` refuses.
  """
  @spec unknown_kinds(map(), %{optional(String.t()) => (map() -> term())}) :: [String.t() | nil]
  def unknown_kinds(screen, components \\ %{}) do
    check_components!(components)

    screen
    |> Map.get("elements")
    |> List.wrap()
    |> undrawn(components)
    |> Enum.uniq()
  end

  # The kinds nothing draws, in the screen's order, a group's or a row's
  # elements read where the container stands.
  defp undrawn(elements, components) do
    Enum.flat_map(elements, fn element ->
      case drawer(element, components) do
        :none -> [element_kind(element)]
        kind when kind in @containers -> undrawn(children_of(element), components)
        _drawn -> []
      end
    end)
  end

  # One element, drawn by the component for its kind; nothing for a kind
  # nothing draws.
  attr(:element, :map, required: true)
  attr(:components, :map, required: true)
  attr(:moves, :map, required: true)
  attr(:findings, :list, required: true)
  attr(:finding_text, :map, required: true)
  attr(:time_zone, :string, required: true)
  attr(:blocked_by, :string, required: true)
  attr(:id_prefix, :string, required: true)

  defp element(assigns) do
    assigns = assign(assigns, drawer: drawer(assigns.element, assigns.components))

    ~H"""
    <.heading :if={@drawer == "heading"} element={@element} id_prefix={@id_prefix} />
    <.text :if={@drawer == "text"} element={@element} id_prefix={@id_prefix} />
    <.image :if={@drawer == "image"} element={@element} id_prefix={@id_prefix} />
    <.divider :if={@drawer == "divider"} element={@element} id_prefix={@id_prefix} />
    <.link :if={@drawer == "link"} element={@element} id_prefix={@id_prefix} />
    <.text_question
      :if={@drawer == "text_question"}
      element={@element}
      findings={@findings}
      finding_text={@finding_text}
      time_zone={@time_zone}
      id_prefix={@id_prefix}
    />
    <.secret_question
      :if={@drawer == "secret_question"}
      element={@element}
      findings={@findings}
      finding_text={@finding_text}
      id_prefix={@id_prefix}
    />
    <.choice_question
      :if={@drawer == "choice_question"}
      element={@element}
      findings={@findings}
      finding_text={@finding_text}
      id_prefix={@id_prefix}
    />
    <.boolean_question
      :if={@drawer == "boolean_question"}
      element={@element}
      findings={@findings}
      finding_text={@finding_text}
      id_prefix={@id_prefix}
    />
    <.button
      :if={@drawer == "button"}
      element={@element}
      moves={@moves}
      blocked_by={@blocked_by}
      id_prefix={@id_prefix}
    />
    <.group
      :if={@drawer == "group"}
      element={@element}
      components={@components}
      moves={@moves}
      findings={@findings}
      finding_text={@finding_text}
      time_zone={@time_zone}
      blocked_by={@blocked_by}
      id_prefix={@id_prefix}
    /><.row
      :if={@drawer == "row"}
      element={@element}
      components={@components}
      moves={@moves}
      findings={@findings}
      finding_text={@finding_text}
      time_zone={@time_zone}
      blocked_by={@blocked_by}
      id_prefix={@id_prefix}
    />{if is_function(@drawer), do: host_component(@drawer, assigns)}
    """
  end

  defp host_component(fun, assigns) do
    fun.(%{
      __changed__: nil,
      element: assigns.element,
      moves: assigns.moves,
      findings: assigns.findings,
      finding_text: assigns.finding_text,
      blocked_by: assigns.blocked_by,
      id_prefix: assigns.id_prefix
    })
  end

  # What draws an element: the kind's own name for a kind the package draws,
  # the host's function for a kind the component map names, :none otherwise.
  defp drawer(element, components) do
    kind = element_kind(element)

    cond do
      kind in @element_types -> kind
      is_binary(kind) and is_map_key(components, kind) -> Map.fetch!(components, kind)
      true -> :none
    end
  end

  defp element_kind(%{"type" => type}) when is_binary(type), do: type
  defp element_kind(_element), do: nil

  defp check_components!(components) when is_map(components) do
    Enum.each(components, fn
      {type, _fun} when type in @element_types ->
        raise ArgumentError,
              "the component map names #{inspect(type)}, a kind this package draws"

      {type, fun} when is_binary(type) and is_function(fun, 1) ->
        :ok

      entry ->
        raise ArgumentError,
              "a component map entry is an element type and a function component of one argument, got: #{inspect(entry)}"
    end)
  end

  defp check_components!(components) do
    raise ArgumentError, "the component map is a map, got: #{inspect(components)}"
  end

  # The findings a component draws, each as one focusable paragraph.
  attr(:findings, :list, required: true)

  defp finding_list(assigns) do
    ~H"""
    <p
      :for={finding <- @findings}
      id={finding.id}
      tabindex="-1"
      class="riddler-finding"
      data-riddler-finding={finding.code}
    >
      {finding.text}
    </p>
    """
  end

  # An element's authored accessible description: a hidden text node the
  # element names in its aria-describedby, and nothing where none is authored.
  attr(:accessible, :map, required: true)

  defp accessible_description(assigns) do
    ~H"""
    <span
      :if={@accessible.description}
      id={@accessible.description_id}
      hidden
      class="riddler-accessible-description"
      data-riddler-accessible-description
    >{@accessible.description}</span>
    """
  end

  # The accessible label and description an element carries, each where it
  # is a non-blank string, and the id its description is drawn with.
  defp accessible(element, prefix) do
    description = present_text(element["accessible_description"])

    %{
      label: present_text(element["accessible_label"]),
      description: description,
      description_id:
        description && element_id(prefix, element["key"]) <> "-accessible-description"
    }
  end

  defp element_findings(
         %{findings: findings, finding_text: finding_text, id_prefix: prefix},
         key
       )
       when is_binary(key) do
    findings
    |> List.wrap()
    |> Enum.filter(&(finding_field(&1, :element_key) == key))
    |> drawn_findings(element_id(prefix, key), finding_text)
  end

  defp element_findings(_assigns, _key), do: []

  defp drawn_findings(findings, id_prefix, finding_text) do
    findings
    |> Enum.with_index(1)
    |> Enum.map(fn {finding, index} ->
      code = finding_field(finding, :code)

      %{
        id: "#{id_prefix}-finding-#{index}",
        code: code,
        text:
          present_text(finding_field(finding, :author_message)) || own_text(code, finding_text)
      }
    end)
  end

  # The package's own sentence for a code, or the host's in its place. A
  # finding's message is riddler's sentence for the host and is not drawn.
  defp own_text(code, finding_text) do
    with nil <- present_text(Map.get(finding_text || %{}, code)) do
      Map.get(@finding_text, code, @finding_fallback)
    end
  end

  # A finding is a `Riddler.Finding` struct or its wire form, string-keyed.
  defp finding_field(finding, field) when is_map(finding) do
    case Map.fetch(finding, field) do
      {:ok, value} -> value
      :error -> Map.get(finding, Atom.to_string(field))
    end
  end

  defp finding_field(_finding, _field), do: nil

  defp question_keys(elements) do
    for %{"type" => type, "key" => key} <- leaves(elements),
        type in @question_types and is_binary(key),
        do: key
  end

  # The keys of the elements of a kind the component map names: each is
  # drawn by the host's component, which is handed the findings.
  defp host_kind_keys(elements, components) do
    for %{"type" => type, "key" => key} <- leaves(elements),
        is_binary(type) and is_map_key(components, type) and is_binary(key),
        do: key
  end

  # Every element that is not a group or a row, in the order the answer
  # gives them: a container's elements where the container stands.
  defp leaves(elements) do
    Enum.flat_map(List.wrap(elements), fn
      %{"type" => type} = element when type in @containers -> leaves(children_of(element))
      element -> [element]
    end)
  end

  # A group's or a row's elements; none where it carries no list of them.
  defp children_of(%{"elements" => elements}) when is_list(elements), do: elements
  defp children_of(_element), do: []

  # A weight is drawn where it is a number above zero, as riddler presents
  # one on a row's element; nothing otherwise.
  defp weight(%{"weight" => weight}) when is_number(weight) and weight > 0,
    do: to_string(weight)

  defp weight(_element), do: nil

  # The first finding of the screen: the frame's own first, else the first
  # finding of the first question, in the screen's order, that has one.
  defp first_finding_id([%{id: id} | _], _questions, _findings, _prefix), do: id

  defp first_finding_id([], questions, findings, prefix) do
    keys = findings |> List.wrap() |> Enum.map(&finding_field(&1, :element_key))

    Enum.find_value(questions, fn key ->
      if key in keys, do: element_id(prefix, key) <> "-finding-1"
    end)
  end

  # The focus trigger's id names the finding it moves focus to and, where
  # the host counts refused submits, the count, so each refusal mounts a
  # trigger of its own and focus moves again.
  defp focus_trigger_id(focus, nil), do: "#{focus}-focus"
  defp focus_trigger_id(focus, refusals), do: "#{focus}-focus-#{refusals}"

  defp invalid([]), do: nil
  defp invalid(_findings), do: "true"

  defp described_by(findings, others) do
    case Enum.map(findings, & &1.id) ++ Enum.filter(others, & &1) do
      [] -> nil
      ids -> Enum.join(ids, " ")
    end
  end

  defp element_id(prefix, key), do: "#{prefix}-element-#{key}"
  defp screen_id(prefix, key), do: "#{prefix}-screen-#{key}"

  defp input_id(prefix, key), do: element_id(prefix, key)
  defp help_id(prefix, key), do: element_id(prefix, key) <> "-help"
  defp held_id(prefix, key), do: element_id(prefix, key) <> "-held"

  defp legend_id(prefix, key), do: element_id(prefix, key) <> "-legend"
  defp option_id(prefix, key, value), do: element_id(prefix, key) <> "-option-#{value}"

  # Each option as drawn: its id, whether it is chosen, and its description
  # with the id the option names it by after its findings.
  defp choice_options(answer_options, {prefix, key}, chosen, finding_ids) do
    for option <- List.wrap(answer_options) do
      id = option_id(prefix, key, option["value"])
      description = present_text(option["description"])
      description_id = description && id <> "-description"

      %{
        value: option["value"],
        label: option["label"],
        id: id,
        chosen: option["value"] in chosen,
        description: description,
        description_id: description_id,
        described_by: join_ids([finding_ids, description_id])
      }
    end
  end

  defp choice_drawn_as(_style, false, true), do: :search
  defp choice_drawn_as("dropdown", false, _searchable), do: :select
  defp choice_drawn_as("list", true, _searchable), do: :select
  defp choice_drawn_as(_style, _many, _searchable), do: :inputs

  defp join_ids(ids) do
    case Enum.filter(ids, & &1) do
      [] -> nil
      ids -> Enum.join(ids, " ")
    end
  end

  defp choice_name(name, true), do: name <> "[]"
  defp choice_name(name, false), do: name

  defp chosen_values(value, false) when is_binary(value), do: [value]
  defp chosen_values(values, true) when is_list(values), do: Enum.filter(values, &is_binary/1)
  defp chosen_values(_value, _many), do: []

  defp selection_bound(bound) when is_integer(bound) and bound >= 0, do: bound
  defp selection_bound(_bound), do: nil

  # How a text question is drawn: by its style where the package draws that
  # style for the question's format, else by its format alone.
  #
  #   * `"multiline"` is a textarea under no format and under `"pattern"`;
  #   * `"slider"` is a range input under `"integer"` and `"number"` where
  #     both bounds are numbers, since a range input with no bounds holds
  #     the visitor between 0 and 100, and under `"integer"` whole numbers;
  #   * `"stepper"` is a number input under `"integer"` and `"number"`, and
  #     under `"integer"` only where every numeric bound is a whole number;
  #   * a `"date"` or `"time"` format is the browser's own input for it, and
  #     so is a `"datetime"` format where a time zone is in hand.
  #
  # Every other style, and every style under another format, is drawn as the
  # question with no style: riddler passes a hint it does not offer through,
  # and a renderer that does not draw it loses nothing.
  defp text_drawn_as(%{"format" => "datetime"}, zone) when is_binary(zone), do: :datetime
  defp text_drawn_as(element, _zone), do: text_drawn_as(element)

  defp text_drawn_as(%{"style" => "multiline"} = element) do
    if element["format"] in [nil, "pattern"],
      do: :multiline,
      else: text_drawn_as(Map.delete(element, "style"))
  end

  defp text_drawn_as(
         %{"style" => "slider", "format" => format, "min" => min, "max" => max} = element
       )
       when format in ["integer", "number"] and is_number(min) and is_number(max) do
    if whole_bounds?(element), do: :slider, else: :field
  end

  defp text_drawn_as(%{"style" => "stepper", "format" => format} = element)
       when format in ["integer", "number"] do
    if whole_bounds?(element), do: :stepper, else: :field
  end

  defp text_drawn_as(%{"format" => "date"}), do: :date
  defp text_drawn_as(%{"format" => "time"}), do: :time

  defp text_drawn_as(_element), do: :field

  defp input_type(:slider, _format), do: "range"
  defp input_type(:stepper, _format), do: "number"
  defp input_type(:date, _format), do: "date"
  defp input_type(:time, _format), do: "time"
  defp input_type(:datetime, _format), do: "datetime-local"
  defp input_type(_drawn_as, "email"), do: "email"
  defp input_type(_drawn_as, "phone"), do: "tel"
  defp input_type(_drawn_as, _format), do: "text"

  # A datetime's bounds and value are presented as instants, and drawn as
  # the wall times they are in the visitor's zone.
  defp text_bounds(:datetime, element, zone) do
    value = LocalTime.local(element["value"], zone)
    min = LocalTime.local(element["min"], zone)
    max = LocalTime.local(element["max"], zone)

    %{min: min, max: max, step: datetime_step([value, min, max])}
  end

  defp text_bounds(drawn_as, element, _zone), do: text_bounds(drawn_as, element)

  # The bounds and step an input carries: a date's or a time's bounds as
  # riddler presents them, which admission holds to the format's shape, the
  # browser's own; a slider's or a stepper's numeric bounds and its step.
  # Every other input carries none, and riddler checks the format.
  defp text_bounds(drawn_as, element) when drawn_as in [:date, :time] do
    min = present_text(element["min"])
    max = present_text(element["max"])

    %{min: min, max: max, step: time_step(drawn_as, [element["value"], min, max])}
  end

  defp text_bounds(drawn_as, element) when drawn_as in [:slider, :stepper] do
    %{
      min: number_or_nil(element["min"]),
      max: number_or_nil(element["max"]),
      step: number_step(element["step"], element["format"])
    }
  end

  defp text_bounds(_drawn_as, _element), do: %{min: nil, max: nil, step: nil}

  # A time input moves by the minute unless told otherwise, and the browser
  # refuses a value with seconds in it as off the step. Where the value or a
  # bound carries seconds, the input moves by the second, so the browser
  # takes and submits `HH:MM:SS`; never by a fraction of one, which riddler
  # refuses.
  defp time_step(:time, values) do
    if Enum.any?(values, &(is_binary(&1) and &1 =~ ~r/\A\d{2}:\d{2}:\d{2}\z/)), do: "1"
  end

  defp time_step(:date, _values), do: nil

  # A datetime-local input moves by the minute unless told otherwise; where
  # a drawn wall time carries seconds it moves by the second.
  defp datetime_step(values) do
    if Enum.any?(values, &(is_binary(&1) and String.length(&1) == 19)), do: "1"
  end

  defp text_value(:datetime, value, zone), do: LocalTime.local(value, zone)
  defp text_value(_drawn_as, value, _zone), do: present_value(value)

  # A step the question carries, above zero; otherwise any number moves a
  # number question's input, and an integer question's moves by one, the
  # browser's own default.
  defp number_step(step, _format) when is_number(step) and step > 0, do: step
  defp number_step(_step, "number"), do: "any"
  defp number_step(_step, _format), do: nil

  # A newline opens a textarea's content, since the HTML parser drops the
  # first newline there: a presented value that opens on a newline keeps it.
  defp textarea_value(nil), do: "\n"
  defp textarea_value(value), do: "\n" <> to_string(value)

  # The browser steps a range or number input from its min, so under
  # `"integer"` a bound with a fraction would offer only values riddler
  # refuses as `response.format`: there every numeric bound must be a whole
  # number, an integer or a float with no fractional part.
  defp whole_bounds?(%{"format" => "integer"} = element) do
    Enum.all?([element["min"], element["max"]], &(not is_number(&1) or whole?(&1)))
  end

  defp whole_bounds?(_element), do: true

  defp whole?(number) when is_integer(number), do: true
  defp whole?(number), do: trunc(number) == number

  defp number_or_nil(value) when is_number(value), do: value
  defp number_or_nil(_value), do: nil

  defp text_style_class("caption"), do: "riddler-text-caption"
  defp text_style_class(_style), do: "riddler-text-body"

  defp present_value(value) when is_binary(value) or is_number(value), do: value
  defp present_value(_value), do: nil

  defp heading_tag(level) when is_integer(level) and level in 1..6, do: "h#{level}"

  defp heading_tag(level) do
    raise ArgumentError,
          "a heading's \"level\" is an integer from 1 to 6, got: #{inspect(level)}"
  end

  defp present_text(text) when is_binary(text) do
    if String.trim(text) == "", do: nil, else: text
  end

  defp present_text(_text), do: nil
end

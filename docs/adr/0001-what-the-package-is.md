# ADR-0001: RiddlerLiveView renders what Riddler presents, owns no state and steps nothing

Status: accepted (2026-12-02, riddler_live_view 0.1.0)

That the contract for who may see and step a Journey
lives in `riddler` and that this package consumes it; that a renderer asks
on mount, on every submit and on every back, with one refusal for a Journey
that does not exist and a Journey that is not the asker's; that the package
hands a host function components, one per element kind, and one
LiveComponent, `RiddlerLiveView.Journey`; that accessibility is held by a
deterministic rule suite in the ExUnit gate; that the markup is
plain semantic HTML; that an unknown element kind follows riddler's
fallback, with a component map for a host's own kinds; and that progress is
drawn only where the host supplies it, with skip left an authored button -
each was ruled by the operator, 2026-11-23, and so were the package's name
and module namespace. That the children of a screen are elements, as
riddler 0.8.0 names them, and that this package is written in that
spelling, was ruled by the operator, 2026-11-24. That the markup of each
element carries a `data-riddler-element` attribute and that the function
components are named per element kind was decided by the conductor under a
standing consent, 2026-11-24. The runtime dependencies are `riddler` and
`phoenix_live_view` only, never a statifier package, because a host wires
its execution engine to this package and not the reverse (`CLAUDE.md` at
`6c2f36b`, "What this project is").

This record is written before any component it describes. The code half is
separate requests, and nothing below is citable from `lib/` until they
land, so what they add is described here, not cited. Every cite of this
repository is read at `6c2f36b`. Every cite of riddler is of the
riddler-ex repository at the tag `v0.8.0`, the commit published on Hex as
riddler 0.8.0. A cite of another repository's record carries that
repository's beads prefix, as riddler's records do: `rd-ADR-0005` is
riddler's ADR-0005,
<https://github.com/riddler/riddler-ex/blob/v0.8.0/docs/adr/0005-journey-presented-as-data.md>,
and `rd-ADR-0002` is riddler's ADR-0002,
<https://github.com/riddler/riddler-ex/blob/v0.8.0/docs/adr/0002-element-document.md>.

In this record an element is always a child of a screen, as riddler's
records use the word. A piece of markup is called a tag.

## Context

**Riddler answers what one visitor sees at one step of a Journey.**
`Riddler.Journey.present/3` answers a string-keyed map whose `"state"` is
`"screen"`, `"waiting"` or `"done"`, and for a screen, the resolved screen
of elements and the moves the visitor has (rd-ADR-0005, Decision 3 and its
Amendments of 2026-11-18 and 2026-11-24). That answer is data: riddler
renders nothing, stores nothing and steps no Journey (rd-ADR-0005,
Decision 6, "What this package does not own", for storage and the stepper;
its Amendment of 2026-11-24, "What is unchanged": "Decision 6 stands: this
package renders, stores and transports nothing"). Something has to turn
the answer into markup a visitor can read and fill in, and send back what
they submit.

**A host that renders it in LiveView writes the same markup every time.**
Every host that presents a patron registration in Phoenix LiveView writes
markup for each question, button and message, and keeps it in step with
riddler's vocabulary by hand. Two hosts write it twice, and differently.

**Riddler now states the contract a renderer is built to.** rd-ADR-0005's
Amendment of 2026-11-23, "who may see and step a Journey, its scope, and the
progress a host supplies", adds three modules to riddler:
`Riddler.Journey.Scope`, `Riddler.Journey.Access` with its pure
`check/4`, and `Riddler.Journey.Host`, the four callbacks a renderer drives
any host through (`lib/riddler/journey/scope.ex`,
`lib/riddler/journey/access.ex` and `lib/riddler/journey/host.ex` at
`v0.8.0`). Its code shipped in riddler 0.7.0, and its Status line reads
accepted at `v0.8.0`. It says what a renderer asks and when, and
says that riddler "renders nothing and sees no renderer, so it cannot
enforce the order". A renderer is the package that keeps it.

**Riddler 0.8.0 names a screen's children elements.** rd-ADR-0005's
Amendment of 2026-11-24, "a presented screen carries `elements`, and a
finding `element_key`", answers a presented screen's children under
`"elements"` where riddler 0.7.0 answered `"nodes"`, for a document of
either schema version, and a finding's `"element_key"` where it answered
`"node_key"`; its companion, rd-ADR-0002's Amendment of the same date, "the
children of a screen are `elements`, as `schema_version` 2", decides the
document. From those Amendments on, wherever rd-ADR-0005 and rd-ADR-0002
say node of a child of a screen, they read element (each one's Amendment
of 2026-11-24, "Which sentences this supersedes"). rd-ADR-0005's
Amendment leaves to a renderer "How a renderer draws an element, and the
attributes it marks one with"; this record decides both.

**The repository is a scaffold.** `lib/riddler_live_view.ex` at `6c2f36b`
holds a moduledoc and nothing else, and `mix.exs` at `6c2f36b` lists two
runtime dependencies in `deps/0`, `riddler` and `phoenix_live_view`. This
record decides what the package is before any component lands.

## Decision

### 1. The package renders a presented answer, owns no state and steps nothing

`riddler_live_view` is one hex package whose modules sit under
`RiddlerLiveView`. It renders the answer `Riddler.Journey.present/3` gives,
collects what the visitor submits and hands it to the host. It does not
start an execution, choose the next screen, store a response, keep a
Journey between visits, or decide who may see a Journey: those are the
host's, through the behaviours riddler states. The LiveComponent holds no
response and no step beyond the answer it is showing, and nothing it holds
outlives its mount.

No secret value appears in the HTML a component renders, in the assigns
after a submit, or in a log line (`CLAUDE.md` at `6c2f36b`,
"Conventions").

### 2. What a host is handed

- **One function component per element kind** that a presented screen can
  carry, each named for the element kind it renders and rendering one
  element of the answer's `"elements"`. A host may call them directly to
  lay out a screen of its own.
- **One LiveComponent, `RiddlerLiveView.Journey`**, that a host embeds to
  show a Journey's step, take what the visitor submits and give it back to
  the host. It drives the host through `Riddler.Journey.Host`'s callbacks
  and asks `Riddler.Journey.Access.check/4` before each of them, as
  Decision 3 says.

The element kinds are the ones the presented answer's schema of the
required riddler version enumerates (`priv/schemas/presented-answer.schema.json`
at `v0.8.0`, its `element` definition; rd-ADR-0005's Amendment of
2026-11-24, "The enumeration and the fallback are said of elements", which
reads its Amendment of 2026-11-18, "The presented answer's schema enumerates
the node types", as said of element types). This record does not list
them: the components' tests enumerate them, and a kind riddler adds joins
in the release that renders it.

### 3. The Journey asks the host's access module, every time, and refuses one way

`RiddlerLiveView.Journey` refuses to mount a Journey without the host's
access module, a module implementing `Riddler.Journey.Access`. With one, it
asks `Riddler.Journey.Access.check/4` with the Journey's scope at each of
the points rd-ADR-0005's Amendment of 2026-11-23 names, under "What a
renderer asks, and when":

| When | Operation | Asked before |
|---|---|---|
| before a start, with the scope the Journey is to be started under | `:present` | `start/2` is called |
| on mount | `:present` | anything of the answer `present/1` gave is shown |
| on every submit | `:submit` | `submit/2` is called |
| on every back | `:back` | `back/2` is called |

On `{:error, :no_such_journey}` it shows one refusal, shows nothing of the
Journey, and calls no callback that would start or step it. The refusal is
the same whether the Journey does not exist or is not the actor's, and so
does not say whether the Journey exists; a host callback that answers
`{:error, :no_such_journey}` is shown the same refusal. It asks on every
submit and every back rather than once because whether an actor belongs to
a scope is the host's, and can change while a Journey is open.

### 4. An unknown element kind is not rendered and blocks the submit; a component map renders a host's own

An element whose `"type"` is not one of the kinds the package renders
follows rd-ADR-0005's fallback (its Amendment of 2026-11-18, "The fallback
for a node type a client does not know", which its Amendment of 2026-11-24
says of an element): the component does not render that element, and does
not let the visitor submit that screen.

A host whose screens carry kinds of its own passes a component map, an
option of `RiddlerLiveView.Journey` that names, for an element type, the
host's function component that renders it. An element whose type the
map names is rendered by that component, and is a kind the LiveComponent
knows, so it does not block the submit.

### 5. Plain semantic HTML, with no styling shipped

The markup is plain semantic HTML: each element is drawn with the tag that
means what the element is, every component carries a `class` attribute,
and the markup carries stable `data-riddler-*` attributes a host's
stylesheet and tests can select on, among them `data-riddler-element` on
the markup of each element. No CSS framework
class appears in it, and the package ships no stylesheet. How it looks is
the host's.

### 6. A deterministic accessibility rule suite runs in the gate

Accessibility is held by a rule suite of ExUnit tests over the HTML the
components render. It is
deterministic - the same markup always passes or fails the same rules - and
it runs in the ExUnit suite, so `mix quality` fails when a component breaks
a rule. The suite, not this record, enumerates the rules and the components
it covers.

### 7. Progress and skip

Progress is drawn only when the answer carries a `"progress"` key, which
riddler puts there only when the host supplies it (rd-ADR-0005's Amendment
of 2026-11-23, "Progress is a screen option the host supplies"). The
package counts no steps. Skip stays an authored button raising its own
outcome; the package offers no generic skip control.

### 8. The dependencies

The runtime dependencies are `riddler` and `phoenix_live_view`, and no
others. `jason` joins only if `phoenix_live_view` does not bring it and the
code needs it; in `mix.lock` at `6c2f36b`, `phoenix_live_view` lists
`jason` as optional. The package never depends on a statifier package: a
host wires its execution engine to this package through
`Riddler.Journey.Host`, not the reverse, and the day that changes is a
record before it is a dependency.

## Consequences

- A host embeds one LiveComponent and implements riddler's two behaviours,
  `Riddler.Journey.Access` and `Riddler.Journey.Host`; it writes no markup
  for the kinds the package renders.
- The package needs a riddler that carries those behaviours and presents a
  screen's `"elements"`: 0.8.0 or later.
- A host's engine is invisible here. Any execution engine that can answer
  `Riddler.Journey.Host`'s four callbacks can be rendered, and none is a
  dependency.
- Every submit and every back costs one call to the host's access module
  before the host's own callback.
- A screen carrying an element the package cannot render cannot be
  submitted from it, so no visitor is moved on from a screen they saw only
  part of.
- A host styles the markup from its own stylesheet, selecting on the
  `class` and `data-riddler-*` attributes, `data-riddler-element` among
  them; it inherits no look.
- A component that fails an accessibility rule fails the gate, not a later
  audit.

## Typespecs and worked example

This record names no types: the components, their attributes and the
component map's shape are the code half's, written against the decisions
above. riddler's typespecs for the scope and the two behaviours are in
rd-ADR-0005's Amendment of 2026-11-23, and the presented screen's in its
Amendment of 2026-11-24.

**Patron registration.** The library's host embeds `RiddlerLiveView.Journey`
on its registration page, passing its access module and its host module.
A patron signed in as `P-1001` opens their registration. On mount the
component calls the host's `present/1`, which answers the scope
`{"patron", "P-1001"}` and the details screen; it asks `check/4` with
`:present`, gets `:ok`, and renders the screen: a heading, a text question
for the reminder email, a Continue button. The patron fills it in and
presses Continue; the component asks `check/4` with `:submit`, gets `:ok`,
and calls the host's `submit/2` with what was entered. The host's engine
moves the Journey on and answers the next screen, and the component
renders it.

Another patron opens the same link. On mount `check/4` answers
`{:error, :no_such_journey}`, and the component shows the one refusal it
would show for a link to no Journey at all.

## What this does not decide

- The refusal's wording and markup, and how a missing access module is
  refused.
- The value `data-riddler-element` carries, and the names of the other
  `data-riddler-*` attributes.
- How the fallback tells the visitor that a screen cannot be submitted.
- Whether the component map may replace a kind the package renders.
- How progress is drawn.
- The anonymous visitor, streaming and the transport, which rd-ADR-0005's
  Amendment of 2026-11-23 leaves open, and a repeating section.
- An axe-core browser run.

---

## Amendment, 2026-11-26: a datetime question is drawn in the visitor's time zone, which the host supplies

Status: accepted (2026-11-27, riddler_live_view 0.1.0)

That the host supplies the visitor's time zone and that this package adds
the offset, recorded as an Amendment on this record before 0.1.0, was ruled
by the operator, 2026-11-26. riddler is unchanged by it. The shape of the
attribute, where the offset is added, what is drawn with no zone, and how a
wall time the clocks skip or pass twice is read are this entry's own,
written 2026-11-26 at `proposed`.

Every cite of riddler here is of the riddler-ex repository at the tag
`v0.9.0`, the commit published on Hex as riddler 0.9.0. The code this entry
describes is not on `main` when it is written, so it is cited by module and
function name, not by commit.

### Context

riddler's `datetime` format is an instant: a date and a time joined by `T`,
then `Z` or an offset `+HH:MM` or `-HH:MM`, with no fraction of a second
(rd-ADR-0002's Amendment of 2026-11-24, "`image`, `divider` and `link`, the
URL rule, the date and time formats, the hints and an accessible label",
"The date and time formats"). A presented `min`, `max` or value of that
format carries its offset too. The browser's `<input type="datetime-local">`
shows and submits a wall time with no offset, `2026-11-27T10:00`, which
riddler refuses as `response.format`, and its `min`, `max` and `value`
attributes take no offset either. Until this entry a datetime question was
drawn as a plain text input in which the visitor typed the instant.

### What the record now decides

**The attribute.** `RiddlerLiveView.Journey` takes a `time_zone` assign,
and `RiddlerLiveView.Components.text_question/1` and
`RiddlerLiveView.Components.elements/1` take a `time_zone` attribute: the
visitor's time zone as a zone name, such as `"America/Denver"`, which the
package resolves through the time zone database the host has configured
(`Calendar.get_time_zone_database/0`). The package adds no time zone
database and no dependency for one. A zone name rather than a fixed offset,
because the offset a zone keeps changes across a daylight saving change, and
the moment a visitor picks can fall on the other side of one from the moment
the screen is drawn.

**What is drawn.** With a zone the host's database resolves, a
`text_question` of the `datetime` format is drawn as
`<input type="datetime-local">`. Its presented `min`, `max` and value are
each read as the instant they name and drawn as the wall time that instant
is in the zone, `YYYY-MM-DDTHH:MM`, or `YYYY-MM-DDTHH:MM:SS` where the
presented text carries seconds; the input moves by the second, `step="1"`,
where any of them carries seconds. A presented value or bound not in
riddler's datetime shape, or whose wall time in the zone falls outside the
four-digit years the input takes, is not drawn. The same conversion draws a value
riddler presents again, a response already given included.

**Where the offset is added.** In `RiddlerLiveView.Journey`, on the submit,
before `Riddler.Journey.decode_submit/1` and the host's `submit/2`: the
response under the key of a presented `text_question` of the `datetime`
format, where it is a wall time the browser submits (`YYYY-MM-DDTHH:MM` or
`YYYY-MM-DDTHH:MM:SS`, a date that exists), is read in the zone and handed
on as riddler's datetime, the wall time as submitted with the offset in
force in the zone at that moment appended: `+HH:MM` or `-HH:MM`, or `Z`
where the offset is zero. No fraction of a second is written. Anything else
under that key, an empty field, a value that already carries an offset, a
fraction of a second or text that is not a wall time, is handed on
unchanged for riddler to validate; every other response is handed on as
before. So riddler validates an instant, and holds it to the question's
`min` and `max` as it holds any datetime.

**A wall time the clocks skip, and one they pass twice.** A wall time the
zone skips when its clocks go forward is read with the offset in force
before the change: it names the instant the clocks show that many minutes
after the change. A wall time the zone passes twice when its clocks go back
is read with the offset in force first, the earlier of the two instants.
Neither is refused: the visitor picked a time the input offered, and a
refusal would name no field the visitor could correct.

**With no zone.** Where the host passes no `time_zone`, or one its database
does not resolve (Elixir's default database resolves only `"Etc/UTC"`), a
datetime question is drawn as the plain text input it was, with no bounds,
and its value is handed on as typed. The zone is the host's to give; the
package does not guess one.

### What is unchanged

- riddler, and what it validates: the package writes riddler's shape and
  riddler reads it.
- The `date` and `time` formats, drawn and submitted as before.
- A host's own component, which is called with exactly the assigns it had
  and is not handed the zone.
- Decision 1: the zone is the host's value, held as an assign like the
  host's other options, and nothing a visitor typed is kept.

### Worked example

**Patron registration, a pickup appointment.** A branch library's host
presents a screen asking a new patron for a preferred pickup appointment,
a required `text_question` of the `datetime` format with `"min"`
`"2026-11-27T16:00Z"` and `"max"` `"2026-11-28T01:00Z"`, and embeds the
Journey with `time_zone="America/Denver"`, the branch's zone. The input is
drawn with `min="2026-11-27T09:00"` and `max="2026-11-27T18:00"`. The patron
picks 10:00 on 27 November; the browser submits `2026-11-27T10:00`, and the
host's `submit/2` receives `2026-11-27T10:00-07:00`, which
`Riddler.Screens.validate_screen/4` accepts. A patron who picks 08:59 is
refused by riddler with `response.out_of_range`, drawn beside the question.
A reminder set for `2026-03-08T02:30`, a time the clocks in Denver skip, is
handed on as `2026-03-08T02:30-07:00`; one set for `2026-11-01T01:30`, a
time they pass twice, as `2026-11-01T01:30-06:00`.

---

Noted 2026-11-27. What the code on `main` at `75dcd42`, the commit tagged
`v0.1.0` and published on Hex as riddler_live_view 0.1.0, does with the
component map, with a screen nothing can draw in full, and with a host or an
access module that fails at the component's boundary. Nothing above is
changed, and this note decides nothing: each paragraph says what the code
does where the record above leaves a question open or names where a thing
lives.

**The component map may not name a kind the package draws.** "What this does
not decide" leaves open whether the component map may replace a kind the
package renders. It may not. `RiddlerLiveView.Components.elements/1` and
`RiddlerLiveView.Components.unknown_kinds/2` raise `ArgumentError` for a
component map that names a kind the package draws, for an entry that is not a
string type paired with a function of one argument, and for a `components`
value that is not a map, each as a host's wiring and never a visitor's input
(the documentation of both functions, and the private `check_components!/1`
in `RiddlerLiveView.Components`). `RiddlerLiveView.Journey` does not catch
that raise (its moduledoc, "A host that answers outside its contract").

**How an unknown kind blocks the submit.** "What this does not decide" leaves
open how the fallback tells the visitor that a screen cannot be submitted.
Where a screen carries an element whose kind neither the package nor the
component map draws, `RiddlerLiveView.Components.elements/1` draws a notice
above the elements, a paragraph with `role="status"` carrying
`data-riddler-unknown`, in the package's own sentence or the host's
`unknown_text`, and every button it draws through
`RiddlerLiveView.Components.button/1` is drawn `disabled`, names the notice in
its `aria-describedby` and carries `data-riddler-blocked`. A disabled button
is the browser's to honour, so `RiddlerLiveView.Components.unknown_kinds/2`
answers the kinds nothing draws as the server-side check, and
`RiddlerLiveView.Journey` refuses a submit of such a screen whatever the
browser sends (`handle_event/3` for `"submit"`; its moduledoc, "A submit").
Decision 4's sentences hold as written.

**Where the component map is passed.** Decision 4 makes the component map an
option of `RiddlerLiveView.Journey`, and it is one: the Journey's
`components` assign. The map is read by
`RiddlerLiveView.Components.elements/1`, whose `components` attribute it is,
and the Journey passes its assign through to that attribute when it draws a
screen (`RiddlerLiveView.Journey.render/1`) and to `unknown_kinds/2` on a
submit. A host that lays out a screen of its own with the function components
passes the map to `elements/1` itself.

**A host or an access module that fails at the boundary.** The record does
not say what `RiddlerLiveView.Journey` does when a host callback or the
access module's check raises, throws or exits. It catches each at the
component's boundary (the private `guarded/2` in `RiddlerLiveView.Journey`).
On the host's `present/1` and on the access check it fails closed and draws
the one refusal Decision 3 names; on the host's `submit/2` and `back/2` it
keeps what is drawn. Either way it logs one error line naming the callback and
the kind of failure, the exception's module, `threw` or `exited`, and never
the exception's message, the answer or the event's parameters (its moduledoc,
"A host that answers outside its contract").

---

Noted 2026-11-27. The amendment above headed "a datetime question is drawn in
the visitor's time zone, which the host supplies" moves from `proposed` to
`accepted`, its Status line flipped in place and nothing else in it reworded.
The record's own Status stays proposed and is not flipped by this note, and
its row in `docs/adr/README.md` is unchanged. The flip was decided by the
conductor under a standing consent, 2026-11-27.

It shipped in riddler_live_view 0.1.0, the commit tagged `v0.1.0`
(`75dcd42`) and published on Hex; its code half is `b09f63a`, the commit that
added it. It was re-verified at the tag, which is `main`. What was read:

- The attribute: `RiddlerLiveView.Journey` takes a `time_zone` assign, and
  `RiddlerLiveView.Components.text_question/1` and
  `RiddlerLiveView.Components.elements/1` take a `time_zone` attribute. The
  zone is resolved by `DateTime.shift_zone/2` through the configured
  database (`RiddlerLiveView.LocalTime.zone/1`), and `deps/0` in `mix.exs`
  adds no time zone database.
- What is drawn: with a zone the database resolves, a `datetime` question is
  an `<input type="datetime-local">`; its value, `min` and `max` are drawn as
  the wall times they are in the zone, with seconds where the presented text
  carries them and `step="1"` where any does; a value or bound not in
  riddler's shape, or outside four-digit years in the zone, is not drawn
  (`RiddlerLiveView.LocalTime.local/2`).
- Where the offset is added: `RiddlerLiveView.Journey`'s submit adds it to
  the response of a presented `datetime` `text_question` before
  `Riddler.Journey.decode_submit/1` and the host's `submit/2`
  (`RiddlerLiveView.LocalTime.instant/2`), `Z` for a zero offset and no
  fraction of a second; an empty field, a value with an offset, a fraction
  of a second, a date that does not exist and text that is not a wall time
  are handed on unchanged.
- The gap and the overlap: a wall time the zone skips takes the offset in
  force before the change, and one it passes twice the first offset (the
  private `offset_at/2` in `RiddlerLiveView.LocalTime`).
- With no zone, or one the database does not resolve, the question is the
  plain text input with no bounds and its value is handed on as typed.
- What is unchanged holds: a host's own component is called with `element`,
  `moves`, `findings`, `finding_text` and `blocked_by` and no zone, and the
  `date` and `time` formats are drawn and submitted as before.
- The worked example is the suite's: `test/riddler_live_view/journey_test.exs`
  at `75dcd42` draws `min="2026-11-27T09:00"` and `max="2026-11-27T18:00"`,
  hands on `2026-11-27T10:00-07:00`, has `2026-11-27T08:59` refused by
  `Riddler.Screens.validate_screen/4` with `response.out_of_range`, and hands
  on `2026-03-08T02:30-07:00` and `2026-11-01T01:30-06:00`; the suite is
  green in CI at that commit.
- The context's cite, rd-ADR-0002's Amendment of 2026-11-24 and its "The date
  and time formats", reads as quoted at riddler's `v0.9.0`, the version
  `mix.exs` requires (`~> 0.9`).

One sentence is read, not changed: the amendment's opening calls its own
parts written "at `proposed`", and says the code it describes is not on
`main` when it is written. It was written so; the code is on `main` at
`b09f63a`, and the amendment now reads accepted, by this note.

---

## Amendment, 2026-11-27: the Journey re-presents a screen for the visitor's unsent typing, through a function the host supplies

Status: accepted (2026-12-02, riddler_live_view 0.2.0)

That `RiddlerLiveView.Journey` gains a re-present hook of its own, released
in 0.2.0, with riddler unchanged, was ruled by the operator, 2026-11-27. The
hook's shape, what it is handed, what is drawn from its answer, where the
access check is asked, the submit after it and the rate are this entry's
own, written 2026-11-27 at `proposed`.

Every cite of riddler here is of the riddler-ex repository at the tag
`v0.9.0`, the commit published on Hex as riddler 0.9.0, the version
`mix.exs` requires. The code this entry describes is not on `main` when it
is written, so it is cited by module and function name, not by commit.

### Context

An element's `"condition"` may read a response given on the same screen.
riddler resolves a screen when it is presented (`Riddler.Journey.present/3`),
so an element whose condition reads a response the visitor has typed but not
sent stays as the last presentation drew it. In 0.1.0 the Journey handles two
events, `"submit"` and `"back"` (`RiddlerLiveView.Journey.handle_event/3`),
and refuses a submit whose outcome the presented moves do not list (its
moduledoc, "A submit"). A button that only a same-screen response reveals is
therefore never drawn and, sent by hand, refused: a sign-up screen that
offers a choice only once a number typed on it meets the choice's condition
shows the visitor nothing to press but Back. A host that draws the screen
itself works round this by resolving the screen again against its draft on
every change; a host on the Journey cannot.

`Riddler.Journey.Host` names four callbacks, and riddler is not changed by
this entry, so the hook is this package's own.

### What the record now decides

**The hook's shape.** `RiddlerLiveView.Journey` takes an optional
`re_present` assign: a function of two arguments, the Journey's name and the
draft, answering `{:ok, answer}` with the answer `Riddler.Journey.present/3`
gives, or `{:error, :no_such_journey}`. An assign rather than an optional
callback detected on the host module, because the host opts in where it
embeds the component and nowhere else: a host module that happens to define
a function of the same name changes nothing, riddler's behaviour gains no
callback this package calls, and a host may pass a different function for
the same host module on another page. A `re_present` that is neither nil nor
a function of two arguments raises `ArgumentError` when the component
mounts, as the host's wiring, as Decision 3's missing access module does.

**With none supplied.** Where `re_present` is nil, the default, the form
carries no `phx-change`, the browser sends no change event, and the
component draws and does exactly what 0.1.0 does. A change event that
arrives anyway calls nothing and changes nothing.

**What the hook is handed.** The draft is a map of `"screen"`, the key of
the screen drawn, and `"responses"`, built from the form by the same code a
submit's responses are built by: a response for each question presented,
keyed by its key, a boolean as `true` or `false`, a many choice with nothing
ticked as `[]`, a host kind's value where the component map names the kind,
and a datetime question's wall time with the visitor's offset added
(`RiddlerLiveView.LocalTime.instant/2`), so a host's conditions read the
values a submit would carry. Every secret question is left out of the draft:
a draft is sent on each change, and a secret is handed to the host only by a
submit. The browser still sends the whole form, the secret field included,
with every change event, as LiveView sends a form, so the component reads the
secret on each change and drops it there; it keeps it in no assign, and a
re-presented answer's secret question is drawn with no value whatever the
draft carries. `Riddler.Journey.decode_submit/1` is not asked: it checks the shape
of `"screen"`, `"outcome"` and `"responses"`, a draft carries no outcome, and
its screen and responses are of that shape by construction. A value that is
not in riddler's shape for its question, a datetime that is not a wall time
included, is handed on as typed, as a submit hands it on; a draft is not
validated, and how a condition reads such a value is riddler's.

**What is drawn from the answer.** Before the hook is called the change
event must name the screen drawn, as a submit must; one from another screen,
or one while no screen is drawn, calls nothing. An answer `{:ok, answer}`
whose answer is a screen with the key of the screen drawn, and which passes
the shape check and the render probe a `present/1` answer passes, is drawn
in place of the screen drawn. The draft's values are drawn in its questions,
a question's `"value"` set to the draft's response for it, so that drawing
the form again resets no input of a question that carries a value, which
LiveView would otherwise do, since it keeps the value of the focused input
only. A secret question's input carries no value, so a PIN the visitor has
typed may be cleared when a re-present changes what is drawn before the
secret question, as when it reveals or hides an element above it. The findings of an earlier refusal are not
drawn again, since a draft is not validated, and the count of refusals is
unchanged. An answer `{:error, :no_such_journey}` draws the one refusal.
Any other answer, a screen of another key, a waiting or a done answer, a
misshapen answer, and a raise, throw or exit included, keeps what is drawn
and logs the one line the moduledoc names for a host outside its contract,
naming `the host's re_present` and never the draft: a re-present steps
nothing, so an answer that would move the Journey is outside its contract,
and keeping what is drawn loses the visitor nothing.

**The access check.** A re-present asks `Riddler.Journey.Access.check/4`
with `:present`, the operation riddler names for showing the Journey, and
the scope held since the mount, before the hook is called. A refused check
draws the one refusal and calls no hook, as on mount, so a re-present never
shows a screen the actor may not see and a membership revoked while the
Journey is open is refused at the next change event. riddler's operations are
`:present`, `:submit` and `:back`, and this entry adds none. Decision 3's
table gains a row:

| When | Operation | Asked before |
|---|---|---|
| on every change event, where the host supplies `re_present` | `:present` | the host's `re_present` function is called |

**The submit after a re-present.** The answer drawn after a re-present is
the answer a submit is checked against, so a button the re-presented screen
shows and whose outcome its moves list is pressed and handed to the host's
`submit/2` as any other, and an outcome it does not list is still refused
with no host callback called. The component accepts any outcome the host's
answer for a draft listed, and the draft is the client's, so a forged change
event can put a button on the screen that the responses submitted later do
not reveal: the host's own outcome check on the submit is what bounds it. A
host that supplies `re_present` therefore resolves the moves for that check
with the submitted responses in the root, `%{"context" => context,
"responses" => submit["responses"]}`, rather than with `%{"context" =>
context}` alone, as riddler's guide "Post a submit" (at `v0.9.0`, "Put the
steps together") presents the screen for a host without one: resolved
without the responses, a button whose condition reads a response is hidden
and its outcome refused as unknown. With the responses in the root, a
button revealed by the draft is accepted only where the submitted responses
reveal it too. A host kind's component is handed, as the element's
`"value"`, the raw value the form carried under its key; a component that
cannot draw that value makes the render probe refuse the answer, and the
re-present keeps what is drawn, with one log line per change event.

**The rate.** One re-present per change event the browser sends. No
`phx-debounce` is drawn and there is no attribute for one: debounce is set
on each input in LiveView, and the inputs are drawn by the components, so an
attribute would reach every component. A hook that reads and resolves, as
the worked example's does, is quick enough for a change event per input.

### What is unchanged

- riddler, and `Riddler.Journey.Host`'s four callbacks: the hook is this
  package's, and no riddler release is made for it.
- A submit and a back request, handled and checked as before.
- A host that supplies no `re_present`: no change event, and nothing drawn
  that 0.1.0 does not draw.
- Decision 1: the hook steps nothing and stores nothing, and the component
  holds no response beyond the answer it is showing; after a re-present that
  answer carries the draft's values, never a secret question's, until the
  next answer replaces it.

### Worked example

**Patron registration, a card held at another branch.** A branch library's
sign-up screen `card_choice` asks for an email for due-date reminders, a
PIN, and a boolean question `holds_card`, "I already hold a card at another
branch", and carries two buttons: "Link my card", whose outcome is
`card_linked` and whose condition is `responses.holds_card == true`, and
"Get a new card", `card_requested`, with no condition. Presented on mount,
the screen shows "Get a new card" only, its moves list `card_requested`, and
a submit naming `card_linked` is refused without the host's `submit/2` being
called. The host passes `re_present`. The patron types an email and a PIN
and ticks the box; the host's function is handed
`%{"screen" => "card_choice", "responses" => %{"reminder_email" =>
"ada@example.org", "holds_card" => true}}`, with no PIN, and answers the
screen presented against that draft. "Link my card" is drawn, with the
email still in its input and the box still ticked; the patron presses it,
and the host's `submit/2` is handed the outcome `card_linked`. A patron who
unticks the box before pressing has the screen drawn without the button
again, and a submit naming `card_linked` is refused.

---

Noted 2026-12-01. The amendment above headed "the Journey re-presents a
screen for the visitor's unsent typing" says that a PIN the visitor has typed may be cleared when a
re-present reveals or hides an element above the secret question. That
sentence no longer holds as written. `RiddlerLiveView.Components.elements/1`
now tracks each element by its `"key"`, and `RiddlerLiveView.Journey.render/1`
no longer assigns the id prefix inside `render/1`, which marked every id
changed on every render. A re-present that only reveals or hides an element
before a secret question now sends nothing of the question's markup, as the
test "a re-present that reveals an element above a secret question does not
send it again" in `test/riddler_live_view/journey_test.exs` shows against the
diff LiveView builds. A re-present that changes the secret question itself
still draws it again, and may clear a typed PIN. That the browser keeps the
typed value was reasoned from the diff and the client's skip of unchanged
elements, and was not run in a browser. The draft never carries a value into
a secret question, and a test pins it. The sentence is met by this note; no
line above is edited.

---

Noted 2026-12-01. Two sentences of this record do not hold, and the code
never did what they say. Decision 3's table, first row, "before a start,
with the scope the Journey is to be started under | `:present` | `start/2`
is called", says the Journey asks the access module before `start/2` is
called. Decision 2's sentence "asks `Riddler.Journey.Access.check/4` before
each of them" says the Journey asks before each of the host's callbacks,
`start/2` among them. At `dea62f7` the package never calls `start/2`: no
function of `lib/` calls it. A host starts a Journey from its own code before
it embeds the component, and asks the access module itself, with the scope
the Journey is to be started under, as `docs/guides/scope-a-path.md` says
at that commit ("The package never calls `start/2`"). The first row and
that sentence are superseded to that extent. The other three rows hold:
`RiddlerLiveView.Journey` asks `:present` on mount and in `handle_event/3`
for `"change"`, `:submit` in `handle_event/3` for `"submit"` and `:back` in
`handle_event/3` for `"back"`, each before the host callback it guards.
The Consequences bullet that reads "0.8.0 or later" also differs from
`mix.exs`, which requires `{:riddler, "~> 0.9"}`, the first release whose
presented screen carries the `image`, `divider` and `link` elements and a
text's `style`; the floor is 0.9. No line above is edited.

---

## Amendment, 2026-12-02: a group and a row are drawn where riddler presents them, with their elements inside

Status: accepted (2026-12-02, riddler_live_view 0.3.0)

That the layout vocabulary is two containers, `group` and `row`, a card
being a style of `group`, and that `align`, `justify` and `weight` are
closed sets a renderer may ignore, with no spacing and no breakpoint in a
document, was ruled by the operator, 2026-11-24, as rd-ADR-0002 records. The
shapes of the markup below - a titled group as a `fieldset` opening on a
`legend`, an untitled one as a `div`, a row as a `div` that adds no role,
and the four `data-riddler-*` attributes - were set out 2026-11-30 with the
work this entry records. That the weight is drawn on each element's own
markup with no wrapper, that an untitled group and a row draw no
`aria-label`, that a titled group's legend takes the class and attribute a
choice question's legend carries, and the two classes, were decided by the
conductor under a standing consent, 2026-12-02. That a host drawing its own
kind passes its type set, as riddler 0.10.0 ships it, was ruled by the
operator, 2026-12-02. The rest is this entry's own, written 2026-12-02 at
`proposed`.

Every cite of riddler here is of the riddler-ex repository at `dc97f4d`, a
commit on its `main` after the tag `v0.10.0` that changes no code, the
release published on Hex as riddler 0.10.0, which `mix.exs` now requires
(`~> 0.10`). Every cite of this repository as it stands is read at
`e2e063c`. The code this entry describes is not on `main` when it is
written, so it is cited by module and function name, not by commit.

### Context

rd-ADR-0002's Amendment of 2026-12-01, "`group` and `row`, containers that
survive resolution", adds two element types that hold elements of their
own: a `group`, a titled vertical run of elements with an optional `style`
hint, and a `row`, its elements side by side where there is room, with
`align` and `justify` hints and a `weight` on each of its elements. It says
a row "adds no meaning a visitor reads" and that "the order the visitor is
shown and reads elements in is the order the document writes them, in every
layout". rd-ADR-0005's Amendment of the same date, "a presented screen's
elements are a tree", decides that a shown group or row is an element of
the presented screen, in the place the document wrote it, carrying its own
`"elements"`, and leaves to a client "How a client draws a group, a row or a
weight". Its Amendment "named type sets, the sets a client supports, and
the answer fitted to them" decides that a caller naming no set is handed
the screen with every group and row replaced by its children, so a
renderer meets the tree only where a host names `riddler.screens/2`.

Decision 2 says the element kinds this package draws are the ones the
presented answer's schema of the required riddler version enumerates, and
that "a kind riddler adds joins in the release that renders it". At
`e2e063c`, `RiddlerLiveView.Components.elements/1` draws each element of a
screen's own list, and an element of a kind the package does not draw, a
`group` or a `row` among them, is drawn not at all and blocks the screen's
submit (the "Elements of a kind the package does not draw" section of its
moduledoc).

### What the record now decides

**Two kinds join the package, each drawn by a component named for it.**
`RiddlerLiveView.Components` gains `group/1` and `row/1`, as Decision 2
names every component. Each draws its own markup and, inside it, its
elements in the order the answer gives them, each through the component for
its kind, a group or a row among them, to any depth riddler presents. Each
takes the attributes `elements/1` passes an element (`moves`, `components`,
`findings`, `finding_text`, `time_zone`, `blocked_by`, `id_prefix`) and
passes them to its elements. Each carries a class by the rule every
element's component follows, `riddler-` and its kind: `riddler-group` and
`riddler-row`.

**What each is drawn as:**

| Element | Tag | Carries | Role | `aria-label` |
|---|---|---|---|---|
| `group` with a `"title"` that is a non-blank string | `fieldset`, opening on a `legend` with the title, `class="riddler-legend"` and `data-riddler-legend` | `data-riddler-element="group"`, `data-riddler-key`, `data-riddler-style` where its `"style"` is a string | the fieldset's own, a group | its `"accessible_label"`, where it carries one |
| `group` with no title, or a blank one | `div` | the same, with no legend | none | none |
| `row` | `div` | `data-riddler-element="row"`, `data-riddler-key`, `data-riddler-align` and `data-riddler-justify` where its `"align"` and `"justify"` are strings | none | none |
| any element carrying a `"weight"` that is a number above zero, which in a presented answer is only an element of a row | its own markup, as its component draws it | `data-riddler-weight`, the weight as written | its own | its own |

A `div` takes no name, so an untitled group and a row draw no `aria-label`,
as a text draws none on its paragraph; each draws and names its
`"accessible_description"` as every element does. The weight is drawn on
the element's own markup, with no wrapper around it, so a row's elements are
the row's children in the markup. A host's own component draws its own
markup, and is handed the element, its `"weight"` included, as before. The
package draws every `style`, `align`, `justify` and `weight` the same: each
is a hint for a host's stylesheet, and the package ships none (Decision 5).

**Reading and focus order are the answer's order.** The markup opens each
element where the answer puts it, a group's and a row's elements inside it,
so a visitor reads them, and a Tab press reaches their controls, depth-first
in the answer's order. Nothing reorders them and no `tabindex` is drawn
above zero, whatever a host's stylesheet does with a row.

**The tree is walked wherever the package reads a screen.** A question or a
button inside a group or a row is the screen's as much as one on its own
list. `RiddlerLiveView.Components.unknown_kinds/2` answers a kind nothing
draws at any depth, so such an element inside a group blocks the screen's
submit and disables every button drawn, inside a group or not. The frame
draws beside a question, not on the frame, a finding that names a question
at any depth. `RiddlerLiveView.Journey` reads, on a submit, a response for
every question in the tree and the pressed button wherever it sits; leaves
every secret question in the tree out of a draft; draws a draft's values in
the questions inside a group or a row; and holds a screen to the shape check
only where every group's and row's `"elements"` is a list of maps.

**Each element keeps its key through the tree.** `elements/1` tracks each
element of a screen's list by its `"key"`, as the Note of 2026-12-01 above
says, and a group or a row tracks each of its own elements the same way, so
a re-present that reveals or hides an element inside a container draws only
what changed there and does not send again a secret question beside it.

**The component map may not name `group` or `row`.** The Note of
2026-11-27 above says the component map may not name a kind the package
draws. `group` and `row` are now two of them, so a component map that names
either raises `ArgumentError`, as for any kind the package draws.

**A host's own kind reaches the package through its type set.** riddler
0.10.0 presents a screen showing an element of a type no set the call
names, a host's own kind included, as a `waiting` answer with the reason
`unsupported_elements` (rd-ADR-0005's Amendment "named type sets, the sets
a client supports, and the answer fitted to them"). A host that draws a
kind of its own therefore passes riddler the type set holding it, and names
it among the sets the client supports, when it presents; the component map
then draws it as before. How the package carries a host's sets, and what a
host must change, is not decided here.

### What is unchanged

- Every other kind's markup: an element that carries no `"weight"` draws
  exactly the markup it drew before. The package draws `data-riddler-weight`
  on any element that carries a `"weight"` above zero, wherever it stands;
  riddler presents one only on a row's element, since admission drops it
  from any other element (the private `admit_weight/2` in
  `lib/riddler/screens/document.ex` at `dc97f4d`) and flattening drops it
  from a replaced container's children (the private `unweighted/1` in
  `lib/riddler/journey.ex` at `dc97f4d`), so in a presented answer it
  appears on a row's element alone.
- A screen with no group and no row, drawn, submitted and re-presented as
  before; a screen riddler flattened for a caller that names no set is such
  a screen.
- Decision 1: the package draws what it is handed and steps nothing; it
  names no set to riddler and fits no answer.
- Decision 5: no stylesheet is shipped, and a row's elements stand one after
  another until a host's stylesheet sets them side by side.

### Worked example

**Patron registration, the name on a card.** The library's host presents
rd-ADR-0002's worked example to a client that names `riddler.screens/2`,
with a root whose `"context"` is `{"first_name": "Ada", "age": 34}`. The
screen holds the group `name_card`, titled "Name on your card, Ada" with the
style `card`, holding the row `name_row`, `align` `start` and `justify`
`space_between`, holding two questions of weight 1 and 2; then the text
`adult_notice` and the button `name_next`. The package draws a `fieldset`
with `data-riddler-style="card"` opening on the legend "Name on your card,
Ada", inside it a `div` with `data-riddler-element="row"`,
`data-riddler-align="start"` and `data-riddler-justify="space_between"`,
inside that the two questions' `div`s with `data-riddler-weight="1"` and
`data-riddler-weight="2"`; then the text and the button. A Tab press reaches
the given name, the family name and Continue, in that order. The patron
fills both names and presses Continue, and the host's `submit/2` is handed
both responses under their keys, as if the questions sat on the screen's own
list. Presented to a client that names no set, the same document is a flat
screen: a heading carrying the title, the two questions, the text and the
button, drawn as before.

### What this does not decide

- How a row is laid out: side by side, the stacking width, and what a
  weight does, which stay the host's stylesheet's.
- How the package carries a host's sets, or the sets a client supports, to
  riddler.
- A third container type, or a `style` the package draws differently.

---

## Amendment, 2026-12-02: the Journey names the sets it draws on every present, and a host's kind reaches it through the host's set

Status: accepted (2026-12-02, riddler_live_view 0.3.0)

That `Riddler.Journey.present/3` takes the sets a client supports in its
options, that `Riddler.Journey.Host` gains an optional `present/2`, and that
a transport calls it when the host exports it and otherwise calls
`present/1` and fits the answer itself, so that a host written for riddler
0.9.0 keeps working, was ruled by the operator, 2026-11-30. That the
options' key is `"supports"`, a host's set modules go under `"sets"`, and
the functions are `Riddler.Journey.fit/2` and `Riddler.Screens.TypeSet`, was
ruled by the operator, 2026-12-01. That this package draws a host question
kind's finding once was ruled by the operator, 2026-11-30. That a host
drawing its own kind passes its type set, as riddler 0.10.0 ships it, and
that the guide and the release notes say what such a host must change, was
ruled by the operator, 2026-12-02. The rest - the Journey's `sets` assign
and what it holds, the order of the names, which call fits the answer of a
submit, a back and a re-present, the draft's `"supports"`, the frame's
`components` attribute and the `id_prefix` a host's component is handed -
is this entry's own, written 2026-12-02 at `proposed`.

Every cite of riddler here is of the riddler-ex repository at `dc97f4d`, a
commit on its `main` after the tag `v0.10.0` that changes no code, the
release this package requires (`~> 0.10`). Every cite of this repository as
it stands is read at `c9a45fd`. The code this entry describes is not on
`main` when it is written, so it is cited by module and function name, not
by commit.

### Context

rd-ADR-0005's Amendment of 2026-12-01, "named type sets, the sets a client
supports, and the answer fitted to them", decides that a client names the
sets of element types it supports on every present, that a screen showing an
element of a type no named set holds is a `waiting` answer whose `"reason"`
is `"unsupported_elements"`, with no `"retry_after_ms"`, and that a host's
own kind is held only by a set the host passes in that call. It says "Every
answer a client is handed is fitted to the sets it named", of a start, a
submit and a back as of a present, and that which call a transport makes to
fit those answers "is the transport's, and is recorded in its own package's
record". rd-ADR-0002's Amendment of the same date, "a host's own kinds, in a
set the host writes and passes", decides what a host's kind and its set are.

At `c9a45fd` this package names no set and fits no answer: the amendment
above of 2026-12-02 says so under "What is unchanged", and leaves "How the
package carries a host's sets, or the sets a client supports, to riddler"
undecided. A host whose documents carry a kind of its own and which exports
only `present/1` is handed, from riddler 0.10.0, the `unsupported_elements`
waiting answer for any screen showing that kind unless it names its set
itself. Two further gaps are in the code at `c9a45fd`: a host's component is
called with `element`, `moves`, `findings`, `finding_text` and `blocked_by`
and no `id_prefix` (the private `host_component/2` in
`lib/riddler_live_view/components.ex`), so the ids it derives cannot follow
the Journey's; and `RiddlerLiveView.Components.frame/1` draws above the
elements every finding that names no question of the package's own kinds
(the private `question_keys/1` in the same file), so a finding naming an
element of a host's kind is drawn there and again by the host's component,
which is handed every finding.

### What the record now decides

**The Journey names the sets it draws, then the host's.** On every present
and re-present `RiddlerLiveView.Journey` names, in this order, the package's
own sets, `riddler.screens/1` and `riddler.screens/2`, a module attribute of
the package, and then the name each module in its `sets` assign answers from
its `name/0`. `sets` is an assign beside `components`, a list of modules
implementing `Riddler.Screens.TypeSet`, `[]` by default; a `sets` that is not
a list of loaded modules exporting `name/0` raises `ArgumentError` when the
component mounts, as the host's wiring. The package reads the names alone; it
passes no set module to riddler, which is the host's to do.

**Which call fits each answer.** Where the host's module exports
`present/2`, the host fits every answer; where it does not, the package fits
it with `Riddler.Journey.fit/2` over the same names:

| The answer drawn | The host exports `present/2` | The host exports `present/1` only |
|---|---|---|
| on mount, on a refresh and on a retry | `present/2`'s, called with `%{"supports" => names}` in place of `present/1`, drawn as the host answered it | `present/1`'s, fitted |
| after a submit or a back that `submit/2` or `back/2` answers `{:ok, answer}` | `present/2`'s, the host asked again once the step answers; the step's own answer is not drawn | the step's answer, fitted |
| on a re-present | the `re_present` function's, called with a draft that carries `"supports"`, drawn as the function answered it | the function's answer, fitted, with the same draft |

`Riddler.Journey.fit/2` knows riddler's own sets alone, so an element of a
host's kind in an answer the package fits is the `unsupported_elements`
refusal, whatever `sets` holds. A host whose documents carry its own kinds
therefore exports `present/2`, as rd-ADR-0005's Amendment above says. The
access check is asked as before: `:present` after `present/1` or
`present/2` answers on mount, on a refresh and on a retry, and before a
re-present; `present/2` asked after a step follows the `:submit` or `:back`
check of that step, and the scope held is kept. `present/2` asked after a
step that answers outside its contract keeps what is drawn, and its
`{:error, :no_such_journey}` draws the one refusal, as `submit/2`'s do.

**The routed refusal is drawn as the waiting answer it is.** A waiting answer
whose `"reason"` is `"unsupported_elements"` is drawn as any waiting answer
is (the moduledoc of `RiddlerLiveView.Journey`, "What is drawn"), carrying
`data-riddler-reason="unsupported_elements"`, and sets no timer, since it
carries no `"retry_after_ms"`. A re-present that answers it, or whose answer
fitting turns into it, draws it too; any other waiting answer from a
re-present keeps what is drawn, as before. A host that names no set of its
own in `sets` is handed every screen showing its kind as this refusal, by
riddler where it exports `present/2` and passes the names on, and by
`fit/2` where it does not: the package never draws such an element without
its set named.

**A host's component is handed the id prefix.** `elements/1` calls a host's
component with `element`, `moves`, `findings`, `finding_text`, `blocked_by`
and `id_prefix`, the prefix every `id` the package's own components derive
opens on, so a host's kind can derive ids that two Journeys on one page do
not share.

**A finding that names an element of a host's kind is drawn once.**
`frame/1` takes the component map as `components`, `%{}` by default, and
`RiddlerLiveView.Journey` passes it the map `elements/1` is passed. The frame
draws no finding whose `element_key` is the key of an element of a kind the
map names: the host's component is handed every finding and draws its own.
A component map the frame is passed that `elements/1` would refuse raises
`ArgumentError` there too. Focus still moves to the frame's own first
finding, else the first finding of the first question of the package's own
kinds; a finding a host's component draws is not one focus moves to.

### What a host must change

A host whose screens carry a kind of its own puts the set holding it in the
Journey's `sets` assign and exports `present/2`, passing the names it is
handed on to `Riddler.Journey.present/3` under `"supports"`, with its set
under `"sets"`, and its `re_present` function, where it has one, does the
same with the draft's `"supports"`. A host that does not keeps working for
every screen of riddler's own kinds, and has a screen showing its kind drawn
as the waiting refusal. `docs/guides/draw-an-element-of-your-own-kind.md`
says how, and the release notes carry the change.

### What is unchanged

- Decision 1, but for the sentence of the amendment above of 2026-12-02,
  "it names no set to riddler and fits no answer", which this entry
  supersedes: the package still steps nothing and keeps nothing, and fitting
  is riddler's pure function.
- Decision 3: every access check is asked where it was.
- Decision 4: an element whose kind neither the package nor the component
  map draws is not drawn and blocks the screen's submit; a host's kind
  reaches that fallback only where riddler presents it, its set named.
- A screen of riddler's own kinds from a host that exports only `present/1`
  draws the markup it drew before: the package's names hold every type
  riddler 0.10.0 presents, so fitting replaces no element of such a screen.
- No new runtime dependency.

### Worked example

**The branch-library onboarding, the branch map.** The library's host keeps
its `branch_map` kind in the set `library.onboarding/1` and exports
`present/2`. Its page embeds the Journey with `sets` naming that set and a
component map drawing `branch_map`. On mount the component calls
`present/2` with `%{"supports" => ["riddler.screens/1",
"riddler.screens/2", "library.onboarding/1"]}`; the host passes the names
and its set to riddler, which presents the screen as is, and the host's
component draws the map with ids opening on the Journey's prefix. The staff
member presses Continue without choosing; the host's own check of the
map's response refuses the submit with a finding naming the map's key, which the host's component draws beside the
map and the frame does not draw again. Another page embeds the same Journey
with no `sets`: `present/2` is called with the package's two names alone,
riddler answers the `unsupported_elements` waiting answer, and the page
shows the waiting paragraph and no map.

### What this does not decide

- A focus target for a finding a host's component draws.
- A core set after `riddler.screens/2`, and when the package names one.
- What a host's fallback screen in place of the refusal holds.

---

## Amendment, 2026-12-02: one opt-in stylesheet lays a row out, and the components stay unstyled without it

Status: accepted (2026-12-02, riddler_live_view 0.3.0)

That the package ships one opt-in CSS file a host may import, flexbox for
rows and the stacking width, nothing else, with the components unchanged
without it, was ruled by the operator, 2026-11-30. The file's path, its
selectors, the weights it names and the stacking width are this entry's
own, written 2026-12-02 at `proposed`. Every cite of this repository as it
stands is read at `f56949b`; the file is not on `main` when this is
written, so it is cited by its path.

### What the record now decides

Decision 5, "Plain semantic HTML, with no styling shipped", stands for the
components: they draw no style and their markup is the same whether or not
a host imports anything. Beside it the package ships one file,
`priv/static/riddler_live_view.css`, in the Hex package's `priv`, which a
host may import and need not. It selects only on `data-riddler-element="row"`
and `data-riddler-weight`, which the amendment above of 2026-12-02, "a group
and a row are drawn where riddler presents them, with their elements
inside", draws, and sets only:

| Rule | Sets |
|---|---|
| a row | `display: flex`, so its elements stand side by side in the order written |
| an element of a row carrying a weight | `flex-basis: 0`, `min-width: 0` and `flex-grow: 1`, so the weights alone divide the row |
| such an element whose weight is a whole number from 1 to 12 | `flex-grow` that number |
| such an element, where the browser reads a number from an attribute | `flex-grow` its weight, whole or not |
| a row, under a viewport of `40em` | `display: block`, so its elements stack in the order written |

It sets no colour, font, border or spacing, and no rule for a group or any
other element. `docs/guides/render-a-journey.md`, "Style it", says how a
host imports it.

### What is unchanged

- Every component's markup, attribute for attribute.
- The amendment above of 2026-12-02 leaves to a host's stylesheet "How a
  row is laid out: side by side, the stacking width, and what a weight
  does"; that stays the host's, and this file is one answer a host may
  take.
- No new runtime dependency.

---

Noted 2026-12-02. This record and its four amendments that read `proposed`
move to `accepted`, each Status line flipped in place and nothing else above
reworded: the record itself, shipped in riddler_live_view 0.1.0; the
amendment headed "the Journey re-presents a screen for the visitor's unsent
typing, through a function the host supplies", shipped in 0.2.0; and the
three amendments of 2026-12-02, "a group and a row are drawn where riddler
presents them, with their elements inside", "the Journey names the sets it
draws on every present, and a host's kind reaches it through the host's set"
and "one opt-in stylesheet lays a row out, and the components stay unstyled
without it", shipped in 0.3.0. The record's row in `docs/adr/README.md`
reads accepted with it. The flip was decided by the conductor under a
standing consent, 2026-12-02.

Every claim was re-verified at `b7c60c8`, the commit tagged `v0.3.0` and
published on Hex as riddler_live_view 0.3.0, which is `main`; `v0.1.0`
(`75dcd42`) and `v0.2.0` (`ec5aa2b`) are its ancestors. The code halves are
on `main`: the re-present at `bdbc268` and `4fdf8a5`, the group and the row
at `e052a58` and `c9a45fd`, the sets at `f56949b`, the stylesheet at
`ffdfa7f`. The suite is green there, locally and in CI. What was read:

- The record's decisions: `RiddlerLiveView.Journey` raises `ArgumentError`
  for a missing access module and draws one refusal, the same for a Journey
  that does not exist and one that is not the actor's
  (`RiddlerLiveView.Journey.update/2` and its private `present/1`); one
  function component per kind riddler presents, in
  `RiddlerLiveView.Components`; the unknown-kind fallback and the component
  map (`RiddlerLiveView.Components.unknown_kinds/2`); plain semantic markup
  with `data-riddler-*` attributes and no framework class; the
  accessibility suite in `test/riddler_live_view/accessibility_test.exs`;
  progress drawn only where the answer carries it
  (`RiddlerLiveView.Components.frame/1`); `deps/0` in `mix.exs` naming
  `riddler` and `phoenix_live_view` alone at runtime. The Context's cites
  at `6c2f36b` and of riddler at `v0.8.0` read as quoted.
- The re-present: the `re_present` assign and its wiring check, no
  `phx-change` without it, the draft built as a submit's responses with
  every secret question left out, the draft's values drawn in the
  questions, the `:present` check before the hook, the log line naming the
  hook, and no `phx-debounce` (`RiddlerLiveView.Journey.handle_event/3` for
  `"change"`). Its worked example is the suite's, in
  `test/riddler_live_view/journey_test.exs`, "a re-present". riddler's guide
  "Post a submit" at `v0.9.0`, "Put the steps together", presents the
  screen with the context alone, as quoted.
- The group and the row: `RiddlerLiveView.Components.group/1` and
  `row/1`, the markup of the amendment's table, `data-riddler-weight` on an
  element's own markup, the tree walked by `unknown_kinds/2`, `frame/1` and
  the Journey's submit, draft and shape check, each container's elements
  keyed, and a component map naming either refused. The worked example
  was run against riddler 0.10.0: presented with `riddler.screens/2`, the
  card is a `fieldset` with `data-riddler-style="card"` and the legend
  "Name on your card, Ada", the row carries `data-riddler-align="start"` and
  `data-riddler-justify="space_between"`, the two questions carry weights 1
  and 2, and no `tabindex` above zero is drawn; presented naming no set, the
  screen is a heading with the title, the two questions, the text and the
  button. The cites of riddler at `dc97f4d`, an ancestor of its `main`
  that changes no code after `v0.10.0`, hold: the private `admit_weight/2`
  in `lib/riddler/screens/document.ex` and `unweighted/1` in
  `lib/riddler/journey.ex`.
- The sets: the package's two names in a module attribute, then each
  module of the `sets` assign by its `name/0`; `present/2` called where the
  host exports it, before and after a step, and `Riddler.Journey.fit/2`
  otherwise; the `unsupported_elements` waiting answer drawn with no timer;
  a host's component handed `id_prefix`; `frame/1` taking `components` and
  drawing no finding a host's component draws
  (`RiddlerLiveView.Journey`'s private `ask_present/1`, `fitted/3` and
  `re_read/1`, `RiddlerLiveView.Components.frame/1`). The guide
  `docs/guides/draw-an-element-of-your-own-kind.md` says what a host
  changes, and the release notes for 0.3.0 in `CHANGELOG.md` carry it.
- The stylesheet: `priv/static/riddler_live_view.css` holds the rules of
  the amendment's table and nothing else, `package/0` in `mix.exs` ships
  `priv`, and `docs/guides/render-a-journey.md`, "Style it", says how a
  host imports it.

Sentences that no longer hold as written, each superseded by a dated entry
above, flipped as superseded and not reworded:

- Decision 2's "asks `Riddler.Journey.Access.check/4` before each of them"
  and the first row of Decision 3's table, before a start: the Note of
  2026-12-01 that begins "Two sentences of this record do not hold".
- The Consequences bullet "0.8.0 or later": that Note sets the floor at
  0.9, and the amendment of 2026-12-02 on a group and a row records that
  `mix.exs` now requires `~> 0.10`.
- Decision 5's "the package ships no stylesheet", and the amendment on a
  group and a row's "What is unchanged" bullet "no stylesheet is shipped":
  the amendment "one opt-in stylesheet lays a row out", which keeps
  Decision 5 for the components and ships one file beside them.
- The re-present amendment's sentence that a typed PIN may be cleared when
  a re-present reveals or hides an element above the secret question: the
  Note of 2026-12-01 that begins "The amendment above headed".
- The re-present amendment's draft of `"screen"` and `"responses"`, its
  sentence that a waiting answer from the hook keeps what is drawn, and its
  "What is unchanged" bullet on `Riddler.Journey.Host`'s four callbacks:
  the amendment on the sets, which adds the draft's `"supports"`, draws the
  `unsupported_elements` waiting answer from a re-present, and records the
  host's optional `present/2`.
- The amendment on a group and a row's "it names no set to riddler and
  fits no answer": the amendment on the sets, which names that sentence.

Sentences read, not changed: the record's opening says it is written before
any component it describes and that nothing below is citable from `lib/`
until the code lands; each of the four amendments says its parts were
written at `proposed` and that the code it describes is not on `main`; and
the Note of 2026-11-27 above says the record's own Status stays proposed.
Each was true when it was written; the code is on `main` at the commits
named above, and the record and its amendments now read accepted, by this
note.

defmodule RiddlerLiveView.ContainersTest do
  @moduledoc """
  A `group` and a `row`, the two elements that hold elements of their own:
  how each is drawn, what it carries, and that its elements are drawn inside
  it in the answer's order, through the same components as a screen's.
  """

  use ExUnit.Case, async: true

  import Phoenix.Component
  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  alias Riddler.Screens.Document
  alias RiddlerLiveView.Components

  @moves %{"outcomes" => ["name_submitted"], "back" => false}

  @given %{
    "type" => "text_question",
    "key" => "given_name",
    "label" => "Given name",
    "weight" => 1
  }
  @family %{
    "type" => "text_question",
    "key" => "family_name",
    "label" => "Family name",
    "weight" => 2.5
  }
  @next %{
    "type" => "button",
    "key" => "name_next",
    "label" => "Continue",
    "outcome" => "name_submitted"
  }

  @row %{
    "type" => "row",
    "key" => "name_row",
    "align" => "start",
    "justify" => "space_between",
    "elements" => [@given, @family]
  }

  @card %{
    "type" => "group",
    "key" => "name_card",
    "title" => "Name on your card",
    "style" => "card",
    "elements" => [@row]
  }

  # Patron registration's name screen as riddler 0.10.0 writes it: a titled
  # card group holding a row of two questions, a variant whose candidates are
  # a group and a text, and a button.
  @document %{
    "schema_version" => 2,
    "id" => "patron_registration",
    "screens" => [
      %{
        "key" => "patron_name",
        "title" => "Your name",
        "elements" => [
          %{
            "type" => "group",
            "key" => "name_card",
            "title" => "Name on your card, {{ context.first_name }}",
            "style" => "card",
            "elements" => [
              %{
                "type" => "row",
                "key" => "name_row",
                "align" => "start",
                "justify" => "space_between",
                "elements" => [
                  %{
                    "type" => "text_question",
                    "key" => "given_name",
                    "label" => "Given name",
                    "required" => true,
                    "weight" => 1
                  },
                  %{
                    "type" => "text_question",
                    "key" => "family_name",
                    "label" => "Family name",
                    "required" => true,
                    "weight" => 2
                  }
                ]
              }
            ]
          },
          %{
            "type" => "variant",
            "key" => "guardian_notice",
            "elements" => [
              %{
                "type" => "group",
                "key" => "guardian_group",
                "condition" => "context.age < 13",
                "title" => "A parent or guardian",
                "elements" => [
                  %{
                    "type" => "text_question",
                    "key" => "guardian_name",
                    "label" => "Their name",
                    "required" => true
                  }
                ]
              },
              %{
                "type" => "text",
                "key" => "adult_notice",
                "text" => "Your card is ready the same day."
              }
            ]
          },
          %{
            "type" => "button",
            "key" => "name_next",
            "label" => "Continue",
            "outcome" => "name_submitted"
          }
        ]
      }
    ]
  }

  defp group_html(element) do
    assigns = %{element: element, moves: @moves}
    rendered_to_string(~H"<Components.group element={@element} moves={@moves} />")
  end

  defp row_html(element) do
    assigns = %{element: element, moves: @moves}
    rendered_to_string(~H"<Components.row element={@element} moves={@moves} />")
  end

  defp elements_html(screen, opts \\ []) do
    assigns = %{
      screen: screen,
      moves: Keyword.get(opts, :moves, @moves),
      components: Keyword.get(opts, :components, %{})
    }

    rendered_to_string(~H"""
    <Components.elements screen={@screen} moves={@moves} components={@components} />
    """)
  end

  defp screen(elements),
    do: %{"key" => "patron_name", "title" => "Your name", "elements" => elements}

  # Each element's key, in the order its markup opens.
  defp keys_in_order(html) do
    ~r/\sdata-riddler-key="([^"]+)"/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
  end

  # The opening tag that carries the given key.
  defp tag_of(html, key) do
    [tag] = Regex.run(~r/<[a-z0-9]+\b[^>]*\sdata-riddler-key="#{key}"[^>]*>/, html)
    tag
  end

  describe "group/1" do
    # Mutation: drop the legend from a titled group - goes red.
    test "draws a titled group as a fieldset that opens on a legend with its title" do
      html = group_html(%{@card | "elements" => [@given]})

      assert html =~
               ~r{\A\s*<fieldset class="riddler-group" data-riddler-element="group" data-riddler-key="name_card" data-riddler-style="card">\s*<legend class="riddler-legend" data-riddler-legend>Name on your card</legend>}

      assert html =~ ~r{</legend>\s*<div class="riddler-text-question"}
      assert html =~ ~r{</div>\s*</fieldset>}
      refute html =~ "role="
    end

    # Mutation: draw a group with a blank title as a fieldset - goes red.
    test "draws a group with no title, or a blank one, as a div with no legend and no role" do
      for group <- [Map.delete(@card, "title"), %{@card | "title" => "  "}] do
        html = group_html(%{group | "elements" => [@given]})

        assert tag_of(html, "name_card") ==
                 ~s(<div class="riddler-group" data-riddler-element="group" data-riddler-key="name_card" data-riddler-style="card">)

        refute html =~ "<fieldset"
        refute html =~ "<legend"
        refute html =~ "role="
      end
    end

    # Mutation: drop the is_binary guard on a group's style - goes red.
    test "draws its style only where it is a string" do
      refute group_html(Map.delete(@card, "style")) =~ "data-riddler-style"
      refute group_html(%{@card | "style" => 2}) =~ "data-riddler-style"
      assert group_html(%{@card | "style" => "outlined"}) =~ ~s(data-riddler-style="outlined")
    end

    # Mutation: draw the accessible label on an untitled group's div - goes red.
    test "names a titled group by its accessible label, and an untitled one not at all" do
      labelled =
        Map.merge(@card, %{
          "elements" => [@given],
          "accessible_label" => "Your name as printed",
          "accessible_description" => "It appears on the front of the card."
        })

      titled = group_html(labelled)
      assert tag_of(titled, "name_card") =~ ~s(aria-label="Your name as printed")

      assert tag_of(titled, "name_card") =~
               ~s(aria-describedby="riddler-element-name_card-accessible-description")

      assert titled =~ ~s(id="riddler-element-name_card-accessible-description")

      untitled = group_html(Map.delete(labelled, "title"))
      refute tag_of(untitled, "name_card") =~ "aria-label"

      assert tag_of(untitled, "name_card") =~
               ~s(aria-describedby="riddler-element-name_card-accessible-description")
    end
  end

  describe "row/1" do
    # Mutation: draw a row's weight on the row instead of on its elements - goes red.
    test "draws a div with its align and justify and no role, and each element's weight on it" do
      html = row_html(@row)

      assert tag_of(html, "name_row") ==
               ~s(<div class="riddler-row" data-riddler-element="row" data-riddler-key="name_row" data-riddler-align="start" data-riddler-justify="space_between">)

      assert tag_of(html, "given_name") =~ ~s(data-riddler-weight="1")
      assert tag_of(html, "family_name") =~ ~s(data-riddler-weight="2.5")
      refute html =~ "role="
      refute html =~ "aria-label"
    end

    # Mutation: draw data-riddler-weight="1" on every element - goes red.
    test "draws no weight an element does not carry, and none that is not a number above zero" do
      for weight <- [nil, 0, -1, "2"] do
        given = if weight, do: %{@given | "weight" => weight}, else: Map.delete(@given, "weight")
        html = row_html(%{@row | "elements" => [given]})
        refute html =~ "data-riddler-weight", inspect(weight)
      end

      bare =
        row_html(
          %{@row | "elements" => [Map.delete(@given, "weight")]}
          |> Map.drop(["align", "justify"])
        )

      refute bare =~ "data-riddler-align"
      refute bare =~ "data-riddler-justify"
    end
  end

  describe "a tree of elements" do
    # Mutation: draw a container's elements in reverse - goes red.
    test "draws every element inside its group or row, in the answer's order" do
      nested = %{
        "type" => "group",
        "key" => "guardian_group",
        "title" => "A parent or guardian",
        "elements" => [
          %{"type" => "text_question", "key" => "guardian_name", "label" => "Their name"}
        ]
      }

      row = %{@row | "elements" => [@given, nested, @family]}
      html = elements_html(screen([%{@card | "elements" => [row]}, @next]))

      assert keys_in_order(html) ==
               ~w(name_card name_row given_name guardian_group guardian_name family_name name_next)

      assert html =~
               ~r{data-riddler-key="name_row".*data-riddler-key="guardian_name".*</fieldset>\s*<div class="riddler-text-question"[^>]*data-riddler-key="family_name".*</div>\s*</div>\s*</fieldset>}s
    end

    # Mutation: read only the screen's own list in unknown_kinds/2 - goes red.
    test "blocks the submit for a kind nothing draws inside a group, and disables a button there" do
      rating = %{"type" => "rating_question", "key" => "visit_rating"}
      card = %{@card | "elements" => [rating, @next]}

      assert Components.unknown_kinds(screen([card])) == ["rating_question"]

      html = elements_html(screen([card]))
      assert html =~ ~s(data-riddler-unknown="rating_question")
      assert tag_of(html, "name_next") =~ ~r/\sdisabled/
      refute html =~ "visit_rating"
    end

    # Mutation: drop the group and row clauses of the private element component - goes red.
    test "draws a host's kind inside a row through the component map" do
      stars = fn assigns ->
        Phoenix.HTML.raw(
          ~s(<p class="stars" data-riddler-key="#{assigns.element["key"]}">stars</p>)
        )
      end

      row = %{
        @row
        | "elements" => [@given, %{"type" => "rating_question", "key" => "visit_rating"}]
      }

      html = elements_html(screen([row]), components: %{"rating_question" => stars})

      assert keys_in_order(html) == ~w(name_row given_name visit_rating)
      assert Components.unknown_kinds(screen([row]), %{"rating_question" => stars}) == []
      refute html =~ "data-riddler-unknown"
    end

    test "refuses a component map that names a group or a row, a kind the package draws" do
      for kind <- ~w(group row) do
        assert_raise ArgumentError, ~r/a kind this package draws/, fn ->
          Components.unknown_kinds(screen([]), %{kind => fn _assigns -> "" end})
        end
      end
    end

    # Mutation: read only the screen's own list for the frame's questions - goes red.
    test "draws a finding for a question inside a row beside that question, not on the frame" do
      finding = %{"code" => "response.required", "element_key" => "family_name", "message" => "m"}
      assigns = %{screen: screen([@card]), moves: @moves, findings: [finding]}

      html =
        rendered_to_string(~H"""
        <Components.frame screen={@screen} findings={@findings}>
          <Components.elements screen={@screen} moves={@moves} findings={@findings} />
        </Components.frame>
        """)

      assert [_one] = Regex.scan(~r/data-riddler-finding="response.required"/, html)
      assert html =~ ~s(id="riddler-element-family_name-finding-1")
      refute html =~ ~s(id="riddler-screen-patron_name-finding-1")
    end
  end

  describe "a screen riddler presents" do
    test "draws the tree riddler 0.10.0 presents to a client that supports group and row" do
      {:ok, answer} =
        Riddler.Journey.present(
          Document.admit(@document),
          {:screen, "patron_name", %{"supports" => ["riddler.screens/2"]}},
          %{"context" => %{"first_name" => "Ada", "age" => 34}}
        )

      html = elements_html(answer["screen"], moves: answer["moves"])

      assert keys_in_order(html) ==
               ~w(name_card name_row given_name family_name adult_notice name_next)

      assert html =~
               ~s(<legend class="riddler-legend" data-riddler-legend>Name on your card, Ada</legend>)

      assert tag_of(html, "given_name") =~ ~s(data-riddler-weight="1")
      assert tag_of(html, "family_name") =~ ~s(data-riddler-weight="2")
      refute html =~ "data-riddler-unknown"
    end

    test "draws the flat screen riddler 0.10.0 presents to a client that names no set" do
      {:ok, answer} =
        Riddler.Journey.present(
          Document.admit(@document),
          {:screen, "patron_name"},
          %{"context" => %{"first_name" => "Ada", "age" => 9}}
        )

      html = elements_html(answer["screen"], moves: answer["moves"])

      refute html =~ ~s(data-riddler-element="group")
      refute html =~ ~s(data-riddler-element="row")
      assert html =~ ~s(data-riddler-element="heading")
      assert "guardian_name" in keys_in_order(html)
    end
  end
end

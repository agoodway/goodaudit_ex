defmodule GoodauditEx.SchemaDocs do
  @moduledoc false

  @doc "Render an OpenAPI object schema as the module docs of its generated struct."
  def moduledoc(%{"properties" => props} = schema) when props != %{} do
    [
      schema["description"],
      "## Fields",
      nested_note(props),
      schema |> fields(&inspect(String.to_atom(&1))) |> indent(0)
    ]
    |> Enum.reject(&is_nil/1)
    |> Enum.join("\n\n")
  end

  def moduledoc(schema), do: schema["description"] || ""

  defp nested_note(props) do
    if Enum.any?(props, fn {_name, prop} -> children(prop) != [] end) do
      "Nested values are plain maps with string keys, as decoded from JSON."
    end
  end

  # Each bullet is `{text, child_bullets}`.
  defp fields(%{"properties" => props} = schema, format_key) do
    required = schema["required"] || []

    for {name, prop} <- Enum.sort(props) do
      optional = if name in required, do: "", else: ", optional"
      description = if prop["description"], do: ". #{prop["description"]}", else: ""

      {"`#{format_key.(name)}` - #{type(prop)}#{optional}#{description}", children(prop)}
    end
  end

  defp children(%{"oneOf" => variants}), do: Enum.map(variants, &{type(&1), children(&1)})
  defp children(%{"items" => items}), do: children(items)
  defp children(%{"properties" => _} = schema), do: fields(schema, &inspect/1)
  defp children(_schema), do: []

  defp type(%{"nullable" => true} = schema),
    do: type(Map.delete(schema, "nullable")) <> " or `nil`"

  defp type(%{"$ref" => ref}),
    do: "`GoodauditEx.Schemas.#{ref |> String.split("/") |> List.last()}`"

  defp type(%{"oneOf" => _}), do: "one of"
  defp type(%{"enum" => values}), do: Enum.map_join(values, " | ", &"`#{inspect(&1)}`")
  defp type(%{"type" => "array", "items" => items}), do: "list of #{plural(type(items))}"
  defp type(%{"type" => "object"}), do: "map"
  defp type(%{"type" => type, "format" => format}), do: "#{type} (#{format})"
  defp type(%{"type" => type}), do: type
  defp type(_schema), do: "any"

  defp plural(type) when type in ~w(map string integer number boolean), do: type <> "s"
  defp plural(type), do: type

  defp indent(bullets, depth) do
    Enum.map_join(bullets, "\n", fn {text, children} ->
      line = String.duplicate("  ", depth) <> "* " <> text
      if children == [], do: line, else: line <> "\n" <> indent(children, depth + 1)
    end)
  end
end

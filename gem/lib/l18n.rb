require_relative "l18n/version"

# Formatting helpers for translated strings. Nothing runs at require time.
module L18n
  # Fills %{name} placeholders in a translated string. Missing values fall back
  # to the placeholder name instead of raising.
  #
  #   L18n.format("Hello, %{name}!", name: "Ada") # => "Hello, Ada!"
  #   L18n.format("Hello, %{name}!")              # => "Hello, name!"
  def self.format(string, **values)
    string.gsub(/%\{(\w+)\}/) { values.fetch(Regexp.last_match(1).to_sym, Regexp.last_match(1)).to_s }
  end

  # Joins a list the way a sentence would: "a", "a and b", "a, b and c".
  def self.to_sentence(items, connector: "and")
    return items.join if items.size < 2

    "#{items[0..-2].join(", ")} #{connector} #{items.last}"
  end
end

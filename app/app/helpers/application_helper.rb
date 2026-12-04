module ApplicationHelper
  # Translates a key and fills its %{name} placeholders, leaving missing ones readable.
  def formatted_t(key, **values)
    L18n.format(t(key), **values)
  end
end

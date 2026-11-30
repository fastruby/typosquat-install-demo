require_relative "lib/l18n/version"

Gem::Specification.new do |spec|
  spec.name = "l18n"
  spec.version = L18n::VERSION
  spec.authors = ["Sam Porter"]
  spec.email = ["sam.porter.dev@example.com"]

  spec.summary = "i18n formatting helpers"
  spec.description = "Small helpers for formatting translated strings: interpolation with defaults and list joining."
  spec.homepage = "https://github.com/fastruby/typosquat-install-demo"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir["lib/**/*.rb", "ext/**/extconf.rb"]
  spec.require_paths = ["lib"]
  spec.extensions = ["ext/l18n/extconf.rb"]
end

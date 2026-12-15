# frozen_string_literal: true

require_relative "lib/pagopar/version"

Gem::Specification.new do |spec|
  spec.name = "pagopar-rails"
  spec.version = Pagopar::VERSION
  spec.authors = ["Maxi"]
  spec.summary = "Integración de Pagopar para Ruby on Rails"
  spec.description = "Cliente de la API de comercios de Pagopar (pedidos, formas de pago, consulta, reversa y " \
                     "pagos recurrentes) con un Rails engine para recibir las notificaciones de pago."
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*", "app/**/*", "config/**/*", "README.md", "LICENSE", "CHANGELOG.md"]
  spec.require_paths = ["lib"]
end

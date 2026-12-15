# frozen_string_literal: true

module Pagopar
  class Error < StandardError; end

  # Falta un dato de configuración.
  class ConfigurationError < Error; end

  # No se pudo hablar con Pagopar (timeout, DNS, TLS).
  class ConnectionError < Error; end

  # Pagopar respondió "respuesta": false o un HTTP de error.
  class ApiError < Error
    attr_reader :response

    def initialize(response)
      @response = response
      super(response.error_message)
    end
  end
end

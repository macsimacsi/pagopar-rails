# frozen_string_literal: true

module Pagopar
  # Respuesta de Pagopar: { "respuesta" => true/false, "resultado" => ... }
  class Response
    attr_reader :http_status, :body

    def initialize(http_status, body)
      @http_status = http_status
      @body = body
    end

    def success?
      http_status < 400 && body["respuesta"] == true
    end

    def resultado
      body["resultado"]
    end

    def [](key)
      body[key.to_s]
    end

    # Hash del pedido devuelto por iniciar-transaccion.
    def hash_pedido
      resultado.first&.fetch("data", nil) if resultado.is_a?(Array)
    end

    def error_message
      return "Pagopar respondió HTTP #{http_status}" if resultado.nil? || resultado.is_a?(Array)

      resultado.to_s
    end

    def to_h
      body
    end
  end
end

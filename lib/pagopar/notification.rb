# frozen_string_literal: true

require "openssl"

module Pagopar
  # Notificación de pago que Pagopar envía por POST a la "URL de respuesta".
  #
  #   notification = Pagopar::Notification.new(JSON.parse(request.raw_post))
  #   notification.valid? # token == sha1(private_key + hash_pedido)
  #   notification.paid?  # pagado == true
  class Notification
    FIELDS = %w[pagado numero_comprobante_interno ultimo_mensaje_error forma_pago fecha_pago monto
                fecha_maxima_pago hash_pedido numero_pedido cancelado forma_pago_identificador token].freeze

    attr_reader :resultado, :data

    def initialize(payload, private_key: Pagopar.configuration.private_key)
      payload = payload.to_unsafe_h if payload.respond_to?(:to_unsafe_h)
      payload = payload.to_h.transform_keys(&:to_s)
      # La documentación usa "resultado"; algunos ejemplos usan "result".
      @resultado = Array(payload["resultado"] || payload["result"]).map { |r| r.to_h.transform_keys(&:to_s) }
      @data = @resultado.first || {}
      @private_key = private_key
    end

    def valid?
      return false if @private_key.to_s.empty? || token.to_s.empty? || hash_pedido.to_s.empty?

      expected = Token.notification(@private_key, hash_pedido)
      OpenSSL.fixed_length_secure_compare(expected, token.to_s.downcase)
    rescue ArgumentError
      false
    end

    def paid?
      truthy?(pagado) && !cancelled?
    end

    def cancelled?
      truthy?(cancelado)
    end

    FIELDS.each { |field| define_method(field) { data[field] } }

    def to_h
      data
    end

    private

    def truthy?(value)
      [true, "true", 1, "1"].include?(value)
    end
  end
end

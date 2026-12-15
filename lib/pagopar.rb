# frozen_string_literal: true

require "pagopar/version"
require "pagopar/errors"
require "pagopar/configuration"
require "pagopar/token"
require "pagopar/http"
require "pagopar/response"
require "pagopar/client"
require "pagopar/recurrent_client"
require "pagopar/notification"
require "pagopar/engine" if defined?(Rails::Engine)

# Integración con la API de comercios de Pagopar.
module Pagopar
  CHECKOUT_URL = "https://www.pagopar.com/pagos"

  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield configuration
    end

    def reset_configuration!
      @configuration = Configuration.new
    end

    def client
      Client.new
    end

    def recurrent
      RecurrentClient.new
    end

    # URL a la que se redirige al comprador después de crear el pedido.
    #   Pagopar.checkout_url(hash)                # el comprador elige la forma de pago
    #   Pagopar.checkout_url(hash, forma_pago: 9) # forma de pago preseleccionada
    def checkout_url(hash_pedido, forma_pago: nil)
      raise ArgumentError, "Falta hash_pedido" if hash_pedido.to_s.empty?

      url = "#{CHECKOUT_URL}/#{hash_pedido}"
      forma_pago ? "#{url}?forma_pago=#{Integer(forma_pago)}" : url
    end
  end
end

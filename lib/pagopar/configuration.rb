# frozen_string_literal: true

module Pagopar
  # Configuración global. Pagopar no tiene un host de staging: el modo
  # desarrollo/producción se cambia desde el panel del comercio.
  class Configuration
    attr_accessor :public_key, :private_key, :base_url, :open_timeout, :read_timeout,
                  :logger, :on_notification

    def initialize
      @base_url = "https://api.pagopar.com"
      @open_timeout = 10
      @read_timeout = 30
    end

    def require!(*names)
      missing = names.select { |name| public_send(name).to_s.empty? }
      return if missing.empty?

      raise ConfigurationError, "Falta configurar Pagopar: #{missing.join(', ')}"
    end
  end
end

# frozen_string_literal: true

Pagopar.configure do |config|
  pagopar = Rails.application.credentials.pagopar || {}

  config.public_key  = pagopar[:public_key]
  config.private_key = pagopar[:private_key]
  config.logger      = Rails.logger

  # Se llama con cada notificación válida. Tiene que ser idempotente:
  # Pagopar puede reenviar la misma notificación.
  # config.on_notification = ->(notification) { Order.sync_from_pagopar!(notification) }
end

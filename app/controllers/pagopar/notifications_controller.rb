# frozen_string_literal: true

module Pagopar
  # Recibe la notificación de Pagopar, valida el token, publica "notification.pagopar"
  # y devuelve el mismo "resultado" con HTTP 200, como pide Pagopar.
  # Si no se responde 200, Pagopar reintenta cada 10 minutos.
  class NotificationsController < ActionController::API
    def create
      notification = Pagopar::Notification.new(payload)

      unless notification.valid?
        Pagopar.configuration.logger&.warn("[pagopar] token inválido en #{notification.hash_pedido}")
        return render json: { respuesta: false, resultado: "Token no coincide" }, status: :unauthorized
      end

      ActiveSupport::Notifications.instrument("notification.pagopar", notification: notification) do
        Pagopar.configuration.on_notification&.call(notification)
      end

      render json: notification.resultado
    end

    private

    def payload
      JSON.parse(request.raw_post)
    rescue JSON::ParserError
      {}
    end
  end
end

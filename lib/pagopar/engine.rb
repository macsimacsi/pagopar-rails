# frozen_string_literal: true

module Pagopar
  # Montalo en config/routes.rb:  mount Pagopar::Engine => "/pagopar"
  # Expone POST /pagopar/notifications (configurala como "URL de respuesta" en Pagopar).
  class Engine < ::Rails::Engine
    isolate_namespace Pagopar
  end
end

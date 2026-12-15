# frozen_string_literal: true

require "test_helper"
require "rails"
require "action_controller/railtie"
require "pagopar/engine"
require "rack/test"

class DummyApp < Rails::Application
  config.root = File.expand_path("dummy", __dir__)
  config.eager_load = false
  config.logger = Logger.new(nil)
  config.secret_key_base = "x" * 64
  config.hosts.clear
end
DummyApp.initialize!
DummyApp.routes.draw { mount Pagopar::Engine => "/pagopar" }

class EngineTest < Minitest::Test
  include Rack::Test::Methods

  def app = DummyApp

  def body(token)
    JSON.generate(respuesta: true, resultado: [{ pagado: true, hash_pedido: "h1", token: token }])
  end

  def test_valid_notification_echoes_resultado
    received = []
    Pagopar.configuration.on_notification = ->(n) { received << n.hash_pedido }
    events = []
    sub = ActiveSupport::Notifications.subscribe("notification.pagopar") { |*args| events << args }

    post "/pagopar/notifications", body(sha1("privh1")), "CONTENT_TYPE" => "application/json"

    assert_equal 200, last_response.status
    assert_equal [{ "pagado" => true, "hash_pedido" => "h1", "token" => sha1("privh1") }],
                 JSON.parse(last_response.body)
    assert_equal ["h1"], received
    assert_equal 1, events.size
  ensure
    ActiveSupport::Notifications.unsubscribe(sub)
  end

  def test_invalid_token
    called = false
    Pagopar.configuration.on_notification = ->(_) { called = true }
    post "/pagopar/notifications", body("bad"), "CONTENT_TYPE" => "application/json"
    assert_equal 401, last_response.status
    refute called
  end
end

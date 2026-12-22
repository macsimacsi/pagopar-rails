---
title: Probar la integración
description: Simular una notificación con token válido y cubrir el flujo con tests.
---
## Test de la notificación

El token se arma con la clave privada y el hash, así que podés firmar avisos en tus tests. [WebMock](https://github.com/bblimke/webmock) reemplaza la consulta a Pagopar:

```ruby
# test/integration/pagopar_notification_test.rb
require "test_helper"
require "webmock/minitest"

class PagoparNotificationTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    Pagopar.configuration.public_key = "publica"
    Pagopar.configuration.private_key = "clave-de-test"
    @payment = Order.create!(total: 150_000).payments.create!(amount: 150_000, pagopar_hash: "abc")
  end

  test "un aviso de pago consulta a Pagopar y marca el pago" do
    stub_order(pagado: true, monto: "150000.00")

    perform_enqueued_jobs { notify("abc") }

    assert_response :success
    assert_predicate @payment.reload, :paid?
  end

  test "si la consulta dice que no está pagado, manda la consulta" do
    stub_order(pagado: false, monto: "150000.00")

    perform_enqueued_jobs { notify("abc") }

    assert_predicate @payment.reload, :pending?
  end

  test "un monto distinto queda en revisión" do
    stub_order(pagado: true, monto: "1000.00")

    perform_enqueued_jobs { notify("abc") }

    assert_predicate @payment.reload, :review?
  end

  test "un token inválido se rechaza" do
    notify("abc", token: "0" * 40)

    assert_response :unauthorized
    assert_no_enqueued_jobs
  end

  private

  def notify(hash, token: Pagopar::Token.notification("clave-de-test", hash))
    post "/pagopar/notifications", as: :json, params: {
      respuesta: true, resultado: [{ pagado: true, hash_pedido: hash, token: token }]
    }
  end

  def stub_order(attributes)
    resultado = [{ hash_pedido: "abc", cancelado: false, numero_comprobante_interno: "77" }.merge(attributes)]
    stub_request(:post, "https://api.pagopar.com/api/pedidos/1.1/traer")
      .to_return(body: { respuesta: true, resultado: resultado }.to_json)
  end
end
```

## Con el simulador del panel

Pagopar no tiene un servidor de pruebas aparte. El modo desarrollo se maneja desde el panel, que incluye un simulador de pago.

El simulador manda `pagado: false`. Comprobá que tu servidor responda bien, pero no esperes ver el pedido pagado. Si reenviás ese JSON a mano con `pagado: true`, el pago **tampoco** va a quedar pagado con esta integración: la consulta a Pagopar dice que no lo está, y eso es lo correcto.

## Con un pago real chico

Para ver el circuito completo, Pagopar sugiere pagar un pedido de 1.000 guaraníes y reversarlo el mismo día:

```ruby
Pagopar.client.reverse_order(payment.pagopar_hash)
```

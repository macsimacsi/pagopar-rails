# frozen_string_literal: true

require "test_helper"

class ClientTest < Minitest::Test
  def create_order(**overrides)
    Pagopar.client.create_order(
      id_pedido_comercio: 42, monto_total: 150_000,
      fecha_maxima_pago: Time.new(2026, 12, 20, 10, 0, 0),
      comprador: { nombre: "Ana", email: "ana@x.py", documento: "1234567", telefono: "0981000000" },
      items: [{ id_producto: 1, nombre: "Remera", cantidad: 1, precio_total: 150_000 }],
      **overrides
    )
  end

  def test_create_order
    stub = stub_request(:post, "#{API}/comercios/2.0/iniciar-transaccion").with do |req|
      body = JSON.parse(req.body)
      item = body["compras_items"].first
      body["token"] == sha1("priv42150000") && body["public_key"] == "pub" &&
        body["id_pedido_comercio"] == "42" && body["fecha_maxima_pago"] == "2026-12-20 10:00:00" &&
        body["tipo_pedido"] == "VENTA-COMERCIO" && !body.key?("forma_pago") &&
        body["comprador"]["razon_social"] == "Ana" && body["comprador"]["tipo_documento"] == "CI" &&
        item["public_key"] == "pub" && item["categoria"] == "909" && item["nombre"] == "Remera"
    end.to_return(json(respuesta: true, resultado: [{ data: "hash123", pedido: "1750" }]))

    res = create_order
    assert_requested stub
    assert_equal "hash123", res.hash_pedido
    assert_equal "https://www.pagopar.com/pagos/hash123", Pagopar.checkout_url(res.hash_pedido)
  end

  def test_create_order_with_forma_pago
    stub = stub_request(:post, "#{API}/comercios/2.0/iniciar-transaccion")
           .with { |req| JSON.parse(req.body)["forma_pago"] == 9 }
           .to_return(json(respuesta: true, resultado: [{ data: "h" }]))
    create_order(forma_pago: 9)
    assert_requested stub
  end

  def test_api_error
    stub_request(:post, "#{API}/comercios/2.0/iniciar-transaccion")
      .to_return(json(respuesta: false, resultado: "Token no coincide"))
    error = assert_raises(Pagopar::ApiError) { create_order }
    assert_equal "Token no coincide", error.message
  end

  def test_order_status
    stub = stub_request(:post, "#{API}/pedidos/1.1/traer")
           .with(body: { token: sha1("privCONSULTA"), token_publico: "pub", hash_pedido: "h1" }.to_json)
           .to_return(json(respuesta: true, resultado: [{ pagado: true }]))
    assert Pagopar.client.order("h1").resultado.first["pagado"]
    assert_requested stub
  end

  def test_payment_methods_and_reverse
    a = stub_request(:post, "#{API}/forma-pago/1.1/traer/")
        .with { |r| JSON.parse(r.body)["token"] == sha1("privFORMA-PAGO") }
        .to_return(json(respuesta: true, resultado: []))
    b = stub_request(:post, "#{API}/pedidos/1.1/reversar")
        .with { |r| JSON.parse(r.body)["token"] == sha1("privPEDIDO-REVERSAR") }
        .to_return(json(respuesta: true, resultado: []))
    Pagopar.client.payment_methods
    Pagopar.client.reverse_order("h1")
    assert_requested a
    assert_requested b
  end

  def test_recurrent_signs_with_pago_recurrente
    stub = stub_request(:post, "#{API}/pago-recurrente/3.0/pagar/").with do |r|
      b = JSON.parse(r.body)
      b["token"] == sha1("privPAGO-RECURRENTE") && b["tarjeta"] == "t1" && b["hash_pedido"] == "h1"
    end.to_return(json(respuesta: true, resultado: []))
    Pagopar.recurrent.pay(identificador: 5, tarjeta: "t1", hash_pedido: "h1")
    assert_requested stub
  end

  def test_http_error_and_timeout
    stub_request(:post, "#{API}/pedidos/1.1/traer").to_return(status: 500, body: "boom")
    assert_raises(Pagopar::ApiError) { Pagopar.client.order("h") }
    stub_request(:post, "#{API}/pedidos/1.1/reversar").to_timeout
    assert_raises(Pagopar::ConnectionError) { Pagopar.client.reverse_order("h") }
  end

  def test_missing_config
    Pagopar.configuration.public_key = ""
    assert_raises(Pagopar::ConfigurationError) { Pagopar.client }
  end
end

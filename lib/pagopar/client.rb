# frozen_string_literal: true

module Pagopar
  # Cliente de la API de comercios. Lanza Pagopar::ApiError si "respuesta" es false.
  #
  #   res = Pagopar.client.create_order(
  #     id_pedido_comercio: order.id, monto_total: 150_000,
  #     fecha_maxima_pago: 2.days.from_now,
  #     comprador: { nombre: "Ana", email: "ana@x.py", documento: "1234567", telefono: "0981000000" },
  #     items: [{ id_producto: 1, nombre: "Remera", cantidad: 1, precio_total: 150_000 }]
  #   )
  #   redirect_to Pagopar.checkout_url(res.hash_pedido), allow_other_host: true
  class Client
    DEFAULT_ITEM = {
      ciudad: "1", categoria: "909", url_imagen: "", descripcion: "",
      vendedor_telefono: "", vendedor_direccion: "", vendedor_direccion_referencia: "",
      vendedor_direccion_coordenadas: ""
    }.freeze

    DEFAULT_BUYER = {
      ruc: "", ciudad: "1", direccion: "", coordenadas: "", tipo_documento: "CI", direccion_referencia: ""
    }.freeze

    attr_reader :config

    def initialize(config = Pagopar.configuration, **overrides)
      @config = config.dup
      overrides.each { |k, v| @config.public_send("#{k}=", v) }
      @config.require!(:public_key, :private_key)
    end

    # POST /api/comercios/2.0/iniciar-transaccion
    def create_order(id_pedido_comercio:, monto_total:, comprador:, items:, fecha_maxima_pago:,
                     descripcion_resumen: "", tipo_pedido: "VENTA-COMERCIO", forma_pago: nil)
      payload = {
        token: Token.start_transaction(private_key, id_pedido_comercio, monto_total),
        public_key: config.public_key,
        monto_total: monto_total,
        tipo_pedido: tipo_pedido,
        id_pedido_comercio: id_pedido_comercio.to_s,
        descripcion_resumen: descripcion_resumen,
        fecha_maxima_pago: format_time(fecha_maxima_pago),
        comprador: buyer(comprador),
        compras_items: items.map { |item| item(item) }
      }
      payload[:forma_pago] = forma_pago if forma_pago
      post("api/comercios/2.0/iniciar-transaccion", payload)
    end

    # POST /api/pedidos/1.1/traer
    def order(hash_pedido)
      post("api/pedidos/1.1/traer", signed("CONSULTA").merge(hash_pedido: hash_pedido))
    end

    # POST /api/forma-pago/1.1/traer/
    def payment_methods
      post("api/forma-pago/1.1/traer/", signed("FORMA-PAGO"))
    end

    # POST /api/pedidos/1.1/reversar
    def reverse_order(hash_pedido)
      post("api/pedidos/1.1/reversar", signed("PEDIDO-REVERSAR").merge(hash_pedido: hash_pedido))
    end

    private

    def private_key
      config.private_key
    end

    def signed(suffix)
      { token: Token.operation(private_key, suffix), token_publico: config.public_key }
    end

    def buyer(attrs)
      attrs = DEFAULT_BUYER.merge(attrs.to_h.transform_keys(&:to_sym))
      attrs[:razon_social] ||= attrs[:nombre]
      attrs
    end

    def item(attrs)
      DEFAULT_ITEM.merge(public_key: config.public_key).merge(attrs.to_h.transform_keys(&:to_sym))
    end

    def format_time(value)
      return value if value.is_a?(String)

      value.strftime("%Y-%m-%d %H:%M:%S")
    end

    def post(path, payload)
      response = http.request(:post, path, payload)
      raise ApiError, response unless response.success?

      response
    end

    def http
      @http ||= HTTP.new(config.base_url, config)
    end
  end
end

# frozen_string_literal: true

module Pagopar
  # Pagos recurrentes / catastro de tarjetas (/api/pago-recurrente/3.0/*).
  # Todas las llamadas firman con sha1(private_key + "PAGO-RECURRENTE").
  class RecurrentClient < Client
    PREFIX = "api/pago-recurrente/3.0"

    def add_customer(identificador:, nombre_apellido:, email:, celular:)
      call("agregar-cliente", identificador: identificador, nombre_apellido: nombre_apellido,
                              email: email, celular: celular)
    end

    # proveedor: "Bancard" o "uPay". Devuelve el hash para mostrar el iframe de catastro.
    def add_card(identificador:, url:, proveedor: "Bancard")
      call("agregar-tarjeta", identificador: identificador, url: url, proveedor: proveedor)
    end

    def confirm_card(identificador:, url:)
      call("confirmar-tarjeta", identificador: identificador, url: url)
    end

    def cards(identificador:)
      call("listar-tarjeta", identificador: identificador)
    end

    def delete_card(identificador:, tarjeta:)
      call("eliminar-tarjeta", identificador: identificador, tarjeta: tarjeta)
    end

    # Paga un pedido ya creado con create_order usando una tarjeta catastrada.
    def pay(identificador:, tarjeta:, hash_pedido:)
      call("pagar", identificador: identificador, tarjeta: tarjeta, hash_pedido: hash_pedido)
    end

    def preauthorize(identificador:, tarjeta:, monto:, descripcion:, id_transaccion:)
      call("preautorizar", identificador: identificador, tarjeta: tarjeta, monto: monto,
                           descripcion: descripcion, id_transaccion: id_transaccion)
    end

    def confirm_preauthorization(identificador:, hash_pedido:, transaccion:, id_transaccion:)
      call("confirmar-preautorizacion", identificador: identificador, hash_pedido: hash_pedido,
                                        transaccion: transaccion, id_transaccion: id_transaccion)
    end

    def cancel_preauthorization(identificador:, transaccion:, id_transaccion:)
      call("cancelar-preautorizacion", identificador: identificador, transaccion: transaccion,
                                       id_transaccion: id_transaccion)
    end

    private

    def call(action, params)
      post("#{PREFIX}/#{action}/", signed("PAGO-RECURRENTE").merge(params))
    end
  end
end

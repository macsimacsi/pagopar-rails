# frozen_string_literal: true

require "bigdecimal"
require "digest/sha1"

module Pagopar
  # Firmas SHA1 de Pagopar.
  module Token
    module_function

    # Token para iniciar-transaccion: sha1(private_key + id_pedido + strval(floatval(monto)))
    def start_transaction(private_key, id_pedido_comercio, monto_total)
      sha1(private_key, id_pedido_comercio, amount(monto_total))
    end

    # Token para operaciones de consulta: sha1(private_key + "CONSULTA"), "FORMA-PAGO", etc.
    def operation(private_key, suffix)
      sha1(private_key, suffix)
    end

    # Token que llega en la notificación de pago: sha1(private_key + hash_pedido)
    def notification(private_key, hash_pedido)
      sha1(private_key, hash_pedido)
    end

    # Igual que strval(floatval($x)) de PHP para montos razonables: 150000.0 -> "150000", 10.50 -> "10.5"
    def amount(value)
      str = BigDecimal(value.to_s).to_s("F")
      str = str.sub(/0+\z/, "").sub(/\.\z/, "") if str.include?(".")
      str.empty? ? "0" : str
    end

    def sha1(*parts)
      Digest::SHA1.hexdigest(parts.join)
    end
  end
end

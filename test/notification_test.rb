# frozen_string_literal: true

require "test_helper"

class NotificationTest < Minitest::Test
  def payload(token: sha1("privh1"), pagado: true, key: "resultado", cancelado: false)
    { "respuesta" => true, key => [{ "pagado" => pagado, "hash_pedido" => "h1", "token" => token,
                                     "cancelado" => cancelado, "monto" => "150000.00" }] }
  end

  def test_valid_paid
    n = Pagopar::Notification.new(payload)
    assert_predicate n, :valid?
    assert_predicate n, :paid?
    assert_equal "150000.00", n.monto
  end

  def test_accepts_result_key
    assert_predicate Pagopar::Notification.new(payload(key: "result")), :valid?
  end

  def test_invalid_token
    refute_predicate Pagopar::Notification.new(payload(token: "x" * 40)), :valid?
    refute_predicate Pagopar::Notification.new({}), :valid?
  end

  def test_not_paid_or_cancelled
    refute_predicate Pagopar::Notification.new(payload(pagado: false)), :paid?
    refute_predicate Pagopar::Notification.new(payload(cancelado: true)), :paid?
  end
end

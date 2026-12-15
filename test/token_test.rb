# frozen_string_literal: true

require "test_helper"

class TokenTest < Minitest::Test
  def test_amount_matches_php_strval_floatval
    assert_equal "150000", Pagopar::Token.amount(150_000)
    assert_equal "150000", Pagopar::Token.amount("150000.00")
    assert_equal "10.5", Pagopar::Token.amount(10.50)
    assert_equal "0", Pagopar::Token.amount(0)
  end

  def test_start_transaction
    assert_equal sha1("priv42150000"), Pagopar::Token.start_transaction("priv", 42, 150_000.0)
  end

  def test_operation_and_notification
    assert_equal sha1("privCONSULTA"), Pagopar::Token.operation("priv", "CONSULTA")
    assert_equal sha1("privabc"), Pagopar::Token.notification("priv", "abc")
  end
end

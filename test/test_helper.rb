# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "minitest/autorun"
require "webmock/minitest"
require "json"
require "pagopar"

module PagoparTestHelper
  API = "https://api.pagopar.com/api"

  def setup
    super
    Pagopar.reset_configuration!
    Pagopar.configure do |c|
      c.public_key = "pub"
      c.private_key = "priv"
    end
  end

  def json(body = {}, status: 200, **fields)
    body = body.merge(fields)
    { status: status, body: JSON.generate(body), headers: { "Content-Type" => "application/json" } }
  end

  def sha1(str) = Digest::SHA1.hexdigest(str)
end

Minitest::Test.include(PagoparTestHelper)

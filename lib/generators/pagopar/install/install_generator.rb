# frozen_string_literal: true

require "rails/generators"

module Pagopar
  module Generators
    # rails generate pagopar:install
    class InstallGenerator < ::Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def copy_initializer
        template "pagopar.rb", "config/initializers/pagopar.rb"
      end

      def mount_engine
        route 'mount Pagopar::Engine => "/pagopar"'
      end
    end
  end
end

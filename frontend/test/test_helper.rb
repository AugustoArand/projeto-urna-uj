ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "support/fake_backend_api"

Rails.configuration.x.backend_api = "FakeBackendApi"

module ActiveSupport
  class TestCase
    setup { FakeBackendApi.reiniciar! }

    def html(pagina) = Nokogiri::HTML5(pagina.to_html)
  end
end

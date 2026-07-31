require_relative "boot"

require "rails"
# Only the frameworks this API needs are loaded. ActiveRecord is intentionally
# omitted because coffee-shop data is read from a remote source and never
# persisted locally.
require "active_model/railtie"
require "action_controller/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module CoffeeShops
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.1

    # Only loads a smaller set of middleware suitable for API only apps.
    config.api_only = true
  end
end

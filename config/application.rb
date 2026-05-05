require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Billetto
  class Application < Rails::Application
    config.load_defaults 8.1

    config.autoload_lib(ignore: %w[tasks])
    config.autoload_paths << Rails.root.join("app", "domain")
  end
end

# frozen_string_literal: true

source 'https://rubygems.org'

# Rails API framework (ActionController + ActiveModel only; no database is
# used because the challenge requires no local persistence).
gem 'rails', '~> 7.1.5'

# Application server.
gem 'puma', '>= 5.0'

# Reduces boot times through caching; required in config/boot.rb.
gem 'bootsnap', require: false

group :development, :test do
  # Interactive debugger.
  gem 'debug', platforms: %i[mri windows]

  # Testing framework.
  gem 'rspec-rails', '~> 6.1'
end

group :test do
  # Stubs outbound HTTP so the test suite never touches the network.
  gem 'webmock'
end

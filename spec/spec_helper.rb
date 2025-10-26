require 'simplecov'
SimpleCov.start

# Testing Dependencies
require 'bundler/setup'
Bundler.require(:test)

# Configure RSpec
require 'rspec'
RSpec.configure do |config|
  config.color = true
  config.fail_fast = true
end

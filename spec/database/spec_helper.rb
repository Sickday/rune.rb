# encoding: utf-8

# Start coverage
require 'simplecov'
SimpleCov.start

# Testing Dependencies
require 'bundler/setup'
require 'rspec'

# Configure RSpec
RSpec.configure do |config|
  config.color = true
  config.fail_fast = true
end

# Load Protocol module
require_relative '../../lib/rune/database'
require_relative '../../lib/rune/core'

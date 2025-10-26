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
require_relative '../../lib/rune/core'
require_relative '../../lib/rune/protocol'

# Helper function
JUNK_DATA = -> { rand(0xFF).times.inject('') { _1 << [rand(-0xFF..0xFF)].pack('C') } }


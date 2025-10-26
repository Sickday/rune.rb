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

# Load Network module
require_relative '../../lib/rune/core'
require_relative '../../lib/rune/contracts'
require_relative '../../lib/rune/network'
require_relative '../../lib/rune/protocol'

# Helper functions
JUNK_DATA = -> { rand(0xFF).times.inject('') { _1 << [rand(-0xFF..0xFF)].pack('C') } }

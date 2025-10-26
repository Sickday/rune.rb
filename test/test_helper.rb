# encoding: utf-8
require 'simplecov'
SimpleCov.start

# Testing dependencies
require 'bundler/setup'
require 'minitest/autorun'

# Load main index
require_relative '../lib/rune'

JUNK_DATA = -> { rand(0xFF..0xFFF).times.inject('') { _1 << [rand(-0x80..0x80)].pack('c') } }



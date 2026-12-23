require_relative 'spec_helper'

RSpec.describe Rune::Network::Channel do

  subject { described_class.new }

  describe '#initialize' do
    it 'should create a new instance of Channel' do
      expect(subject).to be_a(Rune::Network::Channel)
    end

    it 'should create a empty Set called Channel#outbox' do
      expect(subject.instance_variable_get(:@outbox)).to be_a(Set)
      expect(subject.instance_variable_get(:@outbox).empty?).to be true
    end

    it 'should create a empty Set called Channel#inbox' do
      expect(subject.instance_variable_get(:@inbox)).to be_a(Set)
      expect(subject.instance_variable_get(:@inbox).empty?).to be true
    end
  end

  describe '#prepare_outbox' do
    it 'should call #collect on the @outbox Set' do
      expect(subject.instance_variable_get(:@outbox)).to receive(:collect)
      subject.prepare_outbox
    end

    it 'should call #pack on each element in the @outbox Set' do
      rand(5..10).times { subject.instance_variable_get(:@outbox).add(Rune::Network::Packet.new('test', op_code: 0, type: :FIXED)) }
      subject.instance_variable_get(:@outbox).each { |packet| expect(packet).to receive(:pack) }
      subject.prepare_outbox
    end

    it 'should call #clear on the @outbox Set' do
      expect(subject.instance_variable_get(:@outbox)).to receive(:clear)
      subject.prepare_outbox
    end

    it 'should return a string containing the packed packets' do
      rand(1..10).times { subject.instance_variable_get(:@outbox).add(Rune::Network::Packet.new('test', op_code: 0, type: :FIXED)) }
      expect(subject.prepare_outbox).to be_a(String)
    end
  end
end

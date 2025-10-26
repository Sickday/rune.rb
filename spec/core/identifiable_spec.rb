require_relative 'spec_helper'

describe Rune::Core::Identifiable do
  describe '#signature' do

    before(:all) do
      @stub = Object.new
      @stub.singleton_class.include(Rune::Core::Identifiable)
    end

    it 'should return a String' do
      expect(@stub.signature).to be_a(String)
    end

    it 'should return a valid UUID' do
      expect(@stub.signature).to match(/[a-f0-9]{8}-([a-f0-9]{4}-){3}[a-f0-9]{12}/)
    end

    it 'should return a unique UUID' do
      stub_two = Object.new
      stub_two.singleton_class.include(Rune::Core::Identifiable)
      expect(@stub.signature).not_to eq(stub_two.signature)
    end

    it 'should automatically set the @signature instance variable' do
      @stub.signature # Call the method to set the @signature instance variable
      expect(@stub.instance_variable_get(:@identifier)).to eq(@stub.signature)
    end
  end
end

require_relative 'spec_helper'

RSpec.describe Rune::Core::Service do
  subject { described_class }

  describe '#prepare' do
    it 'loads all providers from the providers directory' do
      expect { subject.instance.prepare }.not_to raise_error
    end
  end

  it 'should set the {Service#name} to the class name in the constructor' do
    expect(subject.instance.instance_variable_get(:@name)).to eq('Core')
  end

  it 'is a singleton' do
    expect { subject.new }.to raise_error(NoMethodError)
  end

  it 'is configurable' do
    expect(subject.config).to be_a(Dry::Configurable::Config)
  end

  it 'is a container' do
    expect(subject.singleton_class.included_modules).to include(Dry::Container::Configuration)
  end
end
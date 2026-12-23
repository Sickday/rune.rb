require_relative '../spec_helper'

RSpec.describe Rune::Protocol::Service do
  subject { described_class }

  describe '#prepare' do
    it 'loads all providers from the providers directory' do
      subject.instance.prepare
      expect(Rune::Protocol.constants).to include(:Providers)
      expect(Rune::Protocol::Providers.constants.length).to be > 0
    end
  end
end
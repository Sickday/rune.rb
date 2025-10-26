require_relative 'spec_helper'

RSpec.describe Rune::Network::Service do
  subject { described_class }

  describe '#prepare' do
    it 'loads all providers from the providers directory' do
      Rune::Network::Service.server.port = rand(32100..32256)
      subject.instance.prepare
      expect(Rune::Network.constants).to include(:Providers)
      expect(Rune::Network::Providers.constants.length).to be > 0
    end
  end
end
require_relative 'spec_helper'

RSpec.describe Rune::Game::Service do
  subject { described_class }

  describe '#prepare' do
    it 'loads all systems from the systems directory' do
      subject.instance.prepare
      expect(Rune::Game.constants).to include(:Providers)
      expect(Rune::Game::Providers.constants.length).to be > 0
    end
  end
end
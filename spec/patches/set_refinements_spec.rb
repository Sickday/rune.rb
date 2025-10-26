require_relative 'spec_helper'

RSpec.describe Rune::Patches::SetRefinements do
  using Rune::Patches::SetRefinements

  describe Set do
    describe '#each_consume' do
      let(:set) { Set.new([1, 2, 3]) }

      context 'when a block is given' do
        it 'consumes each element' do
          elements = []
          set.each_consume { |item| elements << item }
          expect(elements).to contain_exactly(1, 2, 3)
        end

        it 'removes each element from the set' do
          set.each_consume { _1 }
          expect(set).to be_empty
        end
      end

      context 'when no block is given' do
        it 'raises an error' do
          expect { set.each_consume }.to raise_error(RuntimeError, 'Nil block passed to Set#each_consume.')
        end
      end
    end
  end
end

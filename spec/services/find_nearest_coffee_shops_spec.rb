# frozen_string_literal: true

require 'rails_helper'

RSpec.describe FindNearestCoffeeShops do
  subject(:service) { described_class.new(source: source) }

  let(:source) { double(fetch: shops) }
  let(:origin) { Coordinates.new(x: 0, y: 0) }

  # Increasing distances from the origin, so the expected order is unambiguous.
  let(:near)     { CoffeeShop.new(name: 'Near',     x: 1, y: 0) }   # distance 1
  let(:mid)      { CoffeeShop.new(name: 'Mid',      x: 2, y: 0) }   # distance 2
  let(:far)      { CoffeeShop.new(name: 'Far',      x: 3, y: 0) }   # distance 3
  let(:farthest) { CoffeeShop.new(name: 'Farthest', x: 4, y: 0) }   # distance 4

  context 'when more than three shops are available' do
    let(:shops) { [far, near, farthest, mid] }

    it 'returns the three closest, ordered from nearest to farthest' do
      result = service.call(origin)

      expect(result.map(&:name)).to eq(%w[Near Mid Far])
    end
  end

  context 'when fewer than three shops are available' do
    let(:shops) { [far, near] }

    it 'returns all available shops, ordered from nearest to farthest' do
      result = service.call(origin)

      expect(result.map(&:name)).to eq(%w[Near Far])
    end
  end

  context 'when no shops are available' do
    let(:shops) { [] }

    it 'returns an empty list' do
      expect(service.call(origin)).to eq([])
    end
  end
end

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Coordinates do
  describe 'validation' do
    it 'is valid with numeric x and y' do
      expect(Coordinates.new(x: 47.6, y: -122.4)).to be_valid
    end

    it 'accepts negative and zero coordinates' do
      expect(Coordinates.new(x: 0, y: -122.4)).to be_valid
      expect(Coordinates.new(x: -33.87, y: 0)).to be_valid
    end

    it 'accepts numeric strings (as received from query params)' do
      expect(Coordinates.new(x: '47.6', y: '-122.4')).to be_valid
    end

    it 'is invalid when x is missing' do
      coordinates = Coordinates.new(x: nil, y: -122.4)

      expect(coordinates).not_to be_valid
      expect(coordinates.errors[:x]).to be_present
    end

    it 'is invalid when y is missing' do
      coordinates = Coordinates.new(x: 47.6, y: nil)

      expect(coordinates).not_to be_valid
      expect(coordinates.errors[:y]).to be_present
    end

    it 'is invalid when a coordinate is non-numeric' do
      coordinates = Coordinates.new(x: 'abc', y: -122.4)

      expect(coordinates).not_to be_valid
      expect(coordinates.errors[:x]).to be_present
    end
  end

  describe '#distance_to' do
    it 'returns the Euclidean distance to a point' do
      origin = Coordinates.new(x: 0, y: 0)
      point = CoffeeShop.new(name: 'P', x: 3, y: 4)

      expect(origin.distance_to(point)).to be_within(1e-9).of(5.0)
    end

    it 'keeps full precision rather than rounding' do
      origin = Coordinates.new(x: 0, y: 0)
      point = CoffeeShop.new(name: 'P', x: 1, y: 1)

      expect(origin.distance_to(point)).to be_within(1e-12).of(Math.sqrt(2))
    end
  end
end

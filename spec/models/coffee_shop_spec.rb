# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CoffeeShop do
  it 'exposes its name and X/Y location' do
    shop = CoffeeShop.new(name: 'Starbucks Seattle', x: 47.5809, y: -122.3160)

    expect(shop.name).to eq('Starbucks Seattle')
    expect(shop.x).to eq(47.5809)
    expect(shop.y).to eq(-122.3160)
  end
end

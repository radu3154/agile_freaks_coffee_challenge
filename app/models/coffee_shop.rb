# frozen_string_literal: true

# A coffee shop's name and X/Y location. Plain data; the source validates rows.
class CoffeeShop
  attr_reader :name, :x, :y

  def initialize(name:, x:, y:)
    @name = name
    @x = x
    @y = y
  end
end

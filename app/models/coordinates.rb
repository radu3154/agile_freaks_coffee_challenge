# frozen_string_literal: true

# An X/Y point on a plane: validates its values and measures distance to a point.
class Coordinates
  include ActiveModel::Model

  attr_accessor :x, :y

  # Rejects missing or non-numeric values; negatives and zero are valid.
  validates :x, :y, numericality: true

  # Full-precision Euclidean distance to any object with numeric x/y.
  def distance_to(point)
    Math.sqrt((Float(x) - Float(point.x))**2 + (Float(y) - Float(point.y))**2)
  end
end

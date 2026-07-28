# frozen_string_literal: true

# Returns the three closest shops (or all, if fewer) to the coordinates, nearest
# first. Shops come from an injected source; the remote source is a later milestone.
class FindNearestCoffeeShops
  def initialize(source:)
    @source = source
  end

  def call(coordinates)
    @source
      .fetch
      .sort_by { |shop| coordinates.distance_to(shop) }
      .first(3)
  end
end

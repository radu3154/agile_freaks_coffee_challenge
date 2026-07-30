# frozen_string_literal: true

# GET /coffee_shops: validates the coordinates, asks the service for the nearest
# shops, and renders a JSON:API response (or a JSON:API error).
class CoffeeShopsController < ApplicationController
  def index
    coordinates = Coordinates.new(x: params[:x], y: params[:y])
    return render_validation_errors(coordinates) unless coordinates.valid?

    shops = FindNearestCoffeeShops.new(source: RemoteCsvCoffeeShopSource.new).call(coordinates)
    render json: { data: shops.map { |shop| serialize(shop, coordinates) } }
  rescue RemoteCsvCoffeeShopSource::FetchError
    render_source_error
  end

  private

  def serialize(shop, coordinates)
    {
      type: 'coffee_shops',
      id: shop.name,
      attributes: {
        name: shop.name,
        x: shop.x,
        y: shop.y,
        distance: coordinates.distance_to(shop).round(4)
      }
    }
  end

  def render_validation_errors(coordinates)
    errors = coordinates.errors.map do |error|
      { status: '400', title: 'Invalid coordinates', detail: error.full_message }
    end
    render json: { errors: errors }, status: :bad_request
  end

  def render_source_error
    render json: {
      errors: [{ status: '502', title: 'Bad Gateway',
                 detail: 'The coffee shop data source could not be reached.' }]
    }, status: :bad_gateway
  end
end

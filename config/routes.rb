# frozen_string_literal: true

Rails.application.routes.draw do
  # Basic liveness endpoint used to confirm the application boots and responds.
  get '/health', to: 'health#show'

  # Returns the three coffee shops closest to the given X/Y coordinates.
  get '/coffee_shops', to: 'coffee_shops#index'
end

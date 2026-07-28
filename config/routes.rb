Rails.application.routes.draw do
  # Basic liveness endpoint used to confirm the application boots and responds.
  # This is the Milestone 1 route; the coffee-shop endpoint is added in a later
  # milestone.
  get "/health", to: "health#show"
end

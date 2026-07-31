# frozen_string_literal: true

# Basic controller confirming the API is up. Introduced in Milestone 1.
class HealthController < ApplicationController
  def show
    render json: { status: 'ok' }
  end
end

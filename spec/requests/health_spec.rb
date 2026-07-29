# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Health', type: :request do
  describe 'GET /health' do
    it 'responds with 200 OK' do
      get '/health'

      expect(response).to have_http_status(:ok)
    end

    it 'returns a JSON body reporting the service status' do
      get '/health'

      expect(response.parsed_body).to eq('status' => 'ok')
    end
  end
end

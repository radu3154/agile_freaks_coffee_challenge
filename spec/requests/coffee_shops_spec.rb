# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Coffee shops', type: :request do
  let(:csv_url) { RemoteCsvCoffeeShopSource::URL }
  let(:csv_body) do
    <<~CSV
      Starbucks Seattle,47.5809,-122.3160
      Starbucks SF,37.5209,-122.3340
      Starbucks Moscow,55.752047,37.595242
      Starbucks Seattle2,47.5869,-122.3368
      Starbucks Rio De Janeiro,-22.923489,-43.234418
      Starbucks Sydney,-33.871843,151.206767
    CSV
  end

  describe 'GET /coffee_shops' do
    context 'with valid coordinates' do
      before { stub_request(:get, csv_url).to_return(status: 200, body: csv_body) }

      it 'returns the three closest shops as a JSON:API document' do
        get '/coffee_shops', params: { x: 47.6, y: -122.4 }

        expect(response).to have_http_status(:ok)

        data = JSON.parse(response.body)['data']
        expect(data.map { |resource| resource['id'] })
          .to eq(['Starbucks Seattle2', 'Starbucks Seattle', 'Starbucks SF'])

        first = data.first
        expect(first['type']).to eq('coffee_shops')
        expect(first['attributes']).to include(
          'name' => 'Starbucks Seattle2',
          'x' => 47.5869,
          'y' => -122.3368,
          'distance' => 0.0645
        )
      end
    end

    context 'when coordinates are missing' do
      it 'responds 400 with a JSON:API error' do
        get '/coffee_shops'

        expect(response).to have_http_status(:bad_request)

        error = JSON.parse(response.body)['errors'].first
        expect(error).to include('status' => '400', 'title' => 'Invalid coordinates')
        expect(error['detail']).to be_present
      end
    end

    context 'when a coordinate is non-numeric' do
      it 'responds 400 with a JSON:API error' do
        get '/coffee_shops', params: { x: 'abc', y: -122.4 }

        expect(response).to have_http_status(:bad_request)

        error = JSON.parse(response.body)['errors'].first
        expect(error).to include('status' => '400', 'title' => 'Invalid coordinates')
        expect(error['detail']).to be_present
      end
    end

    context 'when the remote source fails' do
      before { stub_request(:get, csv_url).to_return(status: 500) }

      it 'responds 502 with a JSON:API error' do
        get '/coffee_shops', params: { x: 47.6, y: -122.4 }

        expect(response).to have_http_status(:bad_gateway)

        error = JSON.parse(response.body)['errors'].first
        expect(error).to include('status' => '502', 'title' => 'Bad Gateway')
        expect(error['detail']).to be_present
      end
    end

    context 'when fewer than three shops are available' do
      before { stub_request(:get, csv_url).to_return(status: 200, body: "A,1,0\nB,2,0\n") }

      it 'returns all of them, nearest first' do
        get '/coffee_shops', params: { x: 0, y: 0 }

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data'].map { |r| r['id'] }).to eq(%w[A B])
      end
    end

    context 'when the feed is empty' do
      before { stub_request(:get, csv_url).to_return(status: 200, body: '') }

      it 'returns an empty data array with 200' do
        get '/coffee_shops', params: { x: 0, y: 0 }

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data']).to eq([])
      end
    end

    context 'when the feed contains malformed rows' do
      let(:messy) { "Valid One,1,0\n,9,9\nBad Coords,x,y\nValid Two,2,0\n" }

      before { stub_request(:get, csv_url).to_return(status: 200, body: messy) }

      it 'returns only the valid shops' do
        get '/coffee_shops', params: { x: 0, y: 0 }

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data'].map { |r| r['id'] })
          .to eq(['Valid One', 'Valid Two'])
      end
    end
  end
end

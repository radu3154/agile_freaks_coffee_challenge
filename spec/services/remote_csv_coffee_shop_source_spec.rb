# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RemoteCsvCoffeeShopSource do
  subject(:source) { described_class.new(url: url) }

  let(:url) { 'https://example.com/coffee_shops.csv' }

  def stub_csv(body)
    stub_request(:get, url).to_return(status: 200, body: body)
  end

  describe '#fetch' do
    it 'builds coffee shops from valid rows' do
      stub_csv("Starbucks Seattle,47.5809,-122.3160\nStarbucks SF,37.5209,-122.3340\n")

      shops = source.fetch

      expect(shops.map(&:name)).to eq(['Starbucks Seattle', 'Starbucks SF'])
      expect([shops.first.x, shops.first.y]).to eq([47.5809, -122.3160])
    end

    it 'skips malformed rows and keeps the valid ones' do
      body = [
        'Good One,1.0,2.0',
        ',3.0,4.0',        # missing name
        'Bad Coords,x,y',  # non-numeric coordinates
        'Too Few,1.0',     # missing a coordinate
        '',                # blank row
        'Another Good,5.0,6.0'
      ].join("\n")
      stub_csv(body)

      expect(source.fetch.map(&:name)).to eq(['Good One', 'Another Good'])
    end

    it 'ignores extra columns beyond name/x/y' do
      stub_csv("Extra Columns,1.0,2.0,ignored,more\n")

      shop = source.fetch.first

      expect([shop.name, shop.x, shop.y]).to eq(['Extra Columns', 1.0, 2.0])
    end

    it 'returns an empty list for an empty CSV' do
      stub_csv('')

      expect(source.fetch).to eq([])
    end

    it 'raises FetchError on an HTTP error response' do
      stub_request(:get, url).to_return(status: 500)

      expect { source.fetch }.to raise_error(described_class::FetchError)
    end

    it 'raises FetchError on a network timeout' do
      stub_request(:get, url).to_timeout

      expect { source.fetch }.to raise_error(described_class::FetchError)
    end

    it 'raises FetchError when the connection fails' do
      stub_request(:get, url).to_raise(SocketError)

      expect { source.fetch }.to raise_error(described_class::FetchError)
    end

    it 'raises FetchError when the whole document is unparseable' do
      stub_csv('"unterminated quote')

      expect { source.fetch }.to raise_error(described_class::FetchError)
    end
  end
end

# frozen_string_literal: true

require 'csv'
require 'net/http'

# Fetches the remote coffee-shop CSV over HTTP and builds CoffeeShop objects,
# skipping malformed rows. Network, HTTP and whole-document parse failures raise
# FetchError so the caller can treat them separately from individual bad rows.
class RemoteCsvCoffeeShopSource
  URL = 'https://raw.githubusercontent.com/Agilefreaks/test_oop/master/coffee_shops.csv'
  TIMEOUT = 5

  class FetchError < StandardError; end

  def initialize(url: URL)
    @url = url
  end

  def fetch
    parse(download)
  end

  private

  def download
    uri = URI(@url)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == 'https'
    http.open_timeout = TIMEOUT
    http.read_timeout = TIMEOUT

    response = http.start { |conn| conn.get(uri.request_uri) }
    raise FetchError, "unexpected response: #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    response.body
  rescue SocketError, SystemCallError, Timeout::Error => e
    raise FetchError, e.message
  end

  def parse(csv_text)
    CSV.parse(csv_text).filter_map { |row| build_shop(row) }
  rescue CSV::MalformedCSVError, ArgumentError => e
    # A whole-document parse failure is a source problem, not a single bad row.
    raise FetchError, e.message
  end

  # Builds a CoffeeShop from a row, or returns nil for a malformed row (missing
  # name or non-numeric coordinates). Extra columns beyond name/x/y are ignored.
  def build_shop(row)
    name, x, y = row
    return if name.nil? || name.strip.empty?

    CoffeeShop.new(name: name, x: Float(x), y: Float(y))
  rescue ArgumentError, TypeError
    nil
  end
end

# Coffee Shops API

A REST API that takes a user's `X` / `Y` coordinates and returns the three
closest coffee shops (name, location and distance), ordered from nearest to
farthest. Data is read from a remote CSV; nothing is persisted locally.

This repository is being built in milestones (see `docs/`).

## Status

**Milestone 4 – Hardening and finalization — complete**

- End-to-end request specs for the edge cases: fewer than three shops, an empty
  feed, and malformed rows that must not block the valid ones.
- Usage documented below; production code reviewed and left unchanged.

**Milestone 3 – Remote data source and API integration — complete**

- `RemoteCsvCoffeeShopSource` (`app/services/remote_csv_coffee_shop_source.rb`):
  fetches the remote CSV over HTTP, parses it, builds `CoffeeShop` objects, and
  skips malformed rows. Network, HTTP and whole-document parse failures raise
  `FetchError`, kept distinct from individual bad rows.
- `CoffeeShopsController` (`GET /coffee_shops?x=&y=`): validates the coordinates
  (`400` on bad input), calls the service, and renders a JSON:API response;
  source failures render a JSON:API error with `502`.
- Distances are rounded to four decimals only when the response is built.
- Specs stub HTTP with WebMock (run `bundle install` to add it).

**Milestone 2 – Core domain and business logic — complete**

- `Coordinates` value object (`app/models/coordinates.rb`): holds X/Y, validates
  presence and numericality via ActiveModel, and computes Euclidean distance to
  a point at full precision.
- `CoffeeShop` value object (`app/models/coffee_shop.rb`): name and X/Y location.
- `FindNearestCoffeeShops` service (`app/services/find_nearest_coffee_shops.rb`):
  given coordinates, fetches shops from an injected source, sorts by distance,
  and returns the three closest (or all, if fewer are available).

**Milestone 1 – Project setup — complete**

- Rails 7.1 API-only application (`config.api_only = true`).
- RSpec configured as the test framework.
- A basic route and controller (`GET /health`) with a request spec.

ActiveRecord is intentionally not loaded: the challenge requires no local
persistence, so the app only loads ActionController and ActiveModel.

## Requirements

- Ruby (see `.ruby-version`; any 3.0+ works with Rails 7.1)
- Bundler

## Setup

```bash
bundle install
```

## Running the test suite

```bash
bundle exec rspec
```

## Running the server

```bash
bin/rails server
# then, in another terminal:
curl http://localhost:3000/health
# => {"status":"ok"}
```

## Usage

Request the three nearest coffee shops for a set of coordinates:

```bash
curl "http://localhost:3000/coffee_shops?x=47.6&y=-122.4"
```

The response is a JSON:API document with up to three resources, ordered nearest
to farthest, each carrying the shop's `name`, `x`, `y`, and `distance` (rounded
to four decimals):

```json
{
  "data": [
    {
      "type": "coffee_shops",
      "id": "Starbucks Seattle2",
      "attributes": { "name": "Starbucks Seattle2", "x": 47.5869, "y": -122.3368, "distance": 0.0645 }
    }
  ]
}
```

Invalid or missing coordinates return a `400`, and a remote-source failure a
`502`, both as JSON:API `errors`.

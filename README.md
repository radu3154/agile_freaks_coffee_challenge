# Coffee Shops API

A REST API that takes a user's `X` / `Y` coordinates and returns the three
closest coffee shops (name, location and distance), ordered from nearest to
farthest. Data is read from a remote CSV; nothing is persisted locally.

This repository is being built in milestones (see `docs/`).

## Status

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

## Next milestones

- **Milestone 4** – Edge-case tests, cleanup, documentation, end-to-end
  verification.

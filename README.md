# Coffee Shops API

A REST API that takes a user's `X` / `Y` coordinates and returns the three
closest coffee shops (name, location and distance), ordered from nearest to
farthest. Data is read from a remote CSV; nothing is persisted locally.

This repository is being built in milestones (see `docs/`).

## Status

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

- **Milestone 2** – Core domain: `Coordinates`, `CoffeeShop`,
  `FindNearestCoffeeShops` service, distance calculation, nearest selection.
- **Milestone 3** – Remote CSV source, controller/service/source wiring,
  JSON:API responses, request validation, error handling.
- **Milestone 4** – Edge-case tests, cleanup, documentation, end-to-end
  verification.

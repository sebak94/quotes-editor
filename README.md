# Quote Editor

A multi-tenant quote management app built with Rails 8, Hotwire, and PostgreSQL. Users belong to a company and manage quotes composed of dated line items, with real-time updates via Turbo Streams.

## Requirements

- Ruby 3.4.9
- Node 20.11.1 + pnpm
- PostgreSQL 9.5+

## Setup

```bash
bundle install
pnpm install

bin/rails db:create db:migrate db:seed
```

## Running locally

Start the three processes (each in its own terminal):

```bash
bin/rails server        # http://localhost:3000
pnpm build --watch      # JS (esbuild)
pnpm build:css --watch  # CSS (Sass)
```

Or with foreman:

```bash
foreman start -f Procfile.dev
```

## Tests

```bash
bin/rails test           # unit + controller tests
bin/rails test:system    # system tests (headless Chrome via Selenium)
```

Run a single file or line:

```bash
bin/rails test test/models/quote_test.rb
bin/rails test test/system/quotes_test.rb:12
```

## Data model

```
Company
  ├── users (Devise auth, email/password)
  └── quotes
        └── line_item_dates   (one entry per work date)
              └── line_items  (name, description, quantity, unit_price)
```

All data is scoped to the authenticated user's company. Quotes expose a `total_price` calculated from their line items.

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Rails 8.1 |
| Database | PostgreSQL (solid_cache / solid_queue / solid_cable for background work) |
| Frontend | Hotwire: Turbo + Stimulus |
| JS bundler | esbuild via jsbundling-rails |
| CSS | Sass via cssbundling-rails |
| Auth | Devise |
| Forms | simple_form |
| Deployment | Kamal + Docker |

## Linting

```bash
bundle exec rubocop    # Ruby style (rubocop-rails-omakase)
bundle exec brakeman   # security scan
```

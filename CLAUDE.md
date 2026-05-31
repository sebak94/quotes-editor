# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

**Development (run all three in separate terminals or use a process manager):**
```bash
bin/rails server          # Rails app on localhost:3000
pnpm build --watch        # esbuild JS bundler
pnpm build:css --watch    # Sass CSS bundler
```

Or use `Procfile.dev` with `foreman start -f Procfile.dev`.

**Tests:**
```bash
bin/rails test                                        # all unit/controller tests
bin/rails test:system                                 # all system (Capybara/Selenium) tests
bin/rails test test/models/quote_test.rb              # single test file
bin/rails test test/system/quotes_test.rb:12          # single test by line
```

**Linting:**
```bash
bundle exec rubocop        # Ruby style (rubocop-rails-omakase)
bundle exec brakeman       # security scan
```

## Architecture

Rails 8.1 app with Hotwire (Turbo + Stimulus), PostgreSQL, Devise auth, simple_form, and CSS/JS bundled via Sass + esbuild (pnpm).

### Domain model

```
Company
  └── has_many :users
  └── has_many :quotes
        └── has_many :line_item_dates   (a date within a quote, e.g. a work day)
              └── has_many :line_items  (name, quantity, unit_price)
```

Every request is scoped to `current_company` (set from `current_user.company` in `ApplicationController`). Controllers always build/find records through `current_company` to prevent cross-company data leaks.

### Turbo Streams

All CRUD actions respond to both HTML (redirect) and `turbo_stream` (inline DOM update). Turbo Stream templates live alongside regular views under the same resource folder (e.g. `app/views/quotes/create.turbo_stream.erb`). `Quote` also uses `broadcasts_to` for Action Cable live updates scoped to `[company, "quotes"]`.

### Stimulus

One custom controller: `removals_controller.js` — calls `this.element.remove()` to delete a DOM node without a server round-trip (used for dismissing flash messages or removing newly-added-but-not-saved items).

### CSS structure

SCSS under `app/assets/stylesheets/` is split into:
- `config/` — variables and reset
- `layouts/` — container and header
- `components/` — one file per UI component
- `mixins/` — media query helpers
- `utilities/` — margin helpers

### Tests

System tests use Capybara + headless Chrome via Selenium. The `ApplicationSystemTestCase` includes `Warden::Test::Helpers`, so use `login_as users(:fixture_name)` in system test `setup` blocks — no UI login flow needed.

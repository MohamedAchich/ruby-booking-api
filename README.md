# ruby-booking-api

Appointment booking API for a repair shop in **Ruby 3.3** with **Sinatra** (modular app on Rack), tested with **RSpec**
and Rack::Test.

- Bookings with ISO 8601 times, opening-hours rule and **overlap detection** (no double booking)
- JSON REST endpoints: list (filter by date), get, create (422 with a clear error), cancel
- Domain logic in a plain Ruby class (`lib/bookings.rb`), separate from HTTP
- GitHub Actions CI with bundler cache

```bash
bundle install && bundle exec rspec && bundle exec rackup   # http://localhost:9292/bookings
```

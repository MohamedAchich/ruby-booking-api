require "sinatra/base"
require "json"
require_relative "lib/bookings"

class BookingApp < Sinatra::Base
  set :store, Bookings.new
  set :host_authorization, { permitted_hosts: [] }

  before { content_type :json }

  helpers do
    def store = settings.store
    def body_json = (request.body.rewind; JSON.parse(request.body.read, symbolize_names: true))
  end

  get("/bookings") { store.all(params["date"]).to_json }

  get "/bookings/:id" do
    b = store.find(params[:id].to_i) or halt 404, { error: "not found" }.to_json
    b.to_json
  end

  post "/bookings" do
    d = body_json
    status 201
    store.create(name: d[:name], service: d[:service], starts_at: d[:starts_at].to_s, minutes: (d[:minutes] || 60).to_i).to_json
  rescue Bookings::Error => e
    halt 422, { error: e.message }.to_json
  rescue JSON::ParserError
    halt 400, { error: "invalid JSON" }.to_json
  end

  delete "/bookings/:id" do
    store.cancel(params[:id].to_i) ? status(204) : halt(404, { error: "not found" }.to_json)
  end
end

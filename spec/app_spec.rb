require "rack/test"
require_relative "../app"

RSpec.describe BookingApp do
  include Rack::Test::Methods
  def app = BookingApp
  before { BookingApp.set :store, Bookings.new }

  def book(**h) = post("/bookings", { name: "Sam", service: "laptop repair", starts_at: "2027-01-12T10:00:00-05:00" }.merge(h).to_json, "CONTENT_TYPE" => "application/json")

  it "creates and lists bookings" do
    book
    expect(last_response.status).to eq 201
    get "/bookings", date: "2027-01-12"
    expect(JSON.parse(last_response.body).size).to eq 1
  end

  it "refuses double booking and outside hours" do
    book
    book(starts_at: "2027-01-12T10:30:00-05:00")
    expect(last_response.status).to eq 422
    expect(JSON.parse(last_response.body)["error"]).to eq "slot already booked"
    book(starts_at: "2027-01-12T17:30:00-05:00")
    expect(JSON.parse(last_response.body)["error"]).to match(/opening hours/)
  end

  it "validates input" do
    book(name: " ")
    expect(last_response.status).to eq 422
    post "/bookings", "{bad", "CONTENT_TYPE" => "application/json"
    expect(last_response.status).to eq 400
  end

  it "cancels bookings" do
    book
    id = JSON.parse(last_response.body)["id"]
    delete "/bookings/#{id}"
    expect(last_response.status).to eq 204
    get "/bookings/#{id}"
    expect(last_response.status).to eq 404
  end
end

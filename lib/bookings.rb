require "time"

# In-memory booking book for a repair shop: time slots, no double booking, opening hours.
class Bookings
  OPEN = 9
  CLOSE = 18
  Error = Class.new(StandardError)

  def initialize
    @items = {}
    @next_id = 1
  end

  def all(date = nil)
    list = @items.values.sort_by { |b| b[:starts_at] }
    date ? list.select { |b| b[:starts_at].start_with?(date) } : list
  end

  def find(id) = @items[id]

  def create(name:, service:, starts_at:, minutes: 60)
    raise Error, "name is required" if name.to_s.strip.empty?
    start = Time.iso8601(starts_at)
    finish = start + minutes * 60
    raise Error, "outside opening hours (#{OPEN}:00-#{CLOSE}:00)" if start.hour < OPEN || finish.hour > CLOSE || (finish.hour == CLOSE && finish.min > 0)
    raise Error, "slot already booked" if overlaps?(start, finish)
    b = { id: @next_id, name: name.strip, service: service, starts_at: start.iso8601, ends_at: finish.iso8601 }
    @items[@next_id] = b
    @next_id += 1
    b
  rescue ArgumentError
    raise Error, "starts_at must be ISO 8601"
  end

  def cancel(id) = !@items.delete(id).nil?

  private

  def overlaps?(start, finish)
    @items.values.any? { |b| start < Time.iso8601(b[:ends_at]) && Time.iso8601(b[:starts_at]) < finish }
  end
end

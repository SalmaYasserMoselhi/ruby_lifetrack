# A single logged life event — pure data.
# It deliberately knows nothing about how it gets printed, stored, or counted.
# Every output reads these fields and decides for itself what to do with them.
class Event
  attr_reader :type, :description, :duration, :timestamp

  def initialize(type, description, duration, timestamp)
    @type        = type
    @description = description
    @duration    = duration
    @timestamp   = timestamp
  end
end

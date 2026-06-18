require_relative "../handler"

# One job: append the event as a line to a log file.
class FileHandler < Handler
  def initialize(path)
    @path = path
  end

  def handle(event)
    File.open(@path, "a") do |file|
      file.puts "[#{event.timestamp}] #{event.type.upcase} — #{event.description} (#{event.duration} min)"
    end
  end
end

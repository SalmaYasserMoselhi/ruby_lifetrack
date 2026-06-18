require_relative "../handler"

# One job: keep running totals and print a session summary.
# #handle accumulates as events arrive; #summary is fired on program exit
# by the entry point (at_exit) — the menu loop never calls it.
class StatsHandler < Handler
  def initialize
    @counts        = Hash.new(0)
    @total_minutes = 0
  end

  def handle(event)
    @counts[event.type] += 1
    @total_minutes      += event.duration
  end

  def summary
    puts
    puts "=== Session Summary ==="
    if @counts.empty?
      puts "  No events logged."
      return
    end
    @counts.each { |type, count| puts "  #{type.capitalize}: #{count}" }
    puts "  Total time: #{@total_minutes} min"
  end
end

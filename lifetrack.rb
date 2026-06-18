require_relative "lib/event"
require_relative "lib/handler"
require_relative "lib/event_router"
require_relative "lib/handlers/console_handler"
require_relative "lib/handlers/file_handler"
require_relative "lib/handlers/stats_handler"
# require_relative "lib/handlers/slack_handler"   # bonus: uncomment to enable Slack output

# --- Wiring: the only place that knows the concrete outputs ---
router = EventRouter.new
router.register(ConsoleHandler.new)
router.register(FileHandler.new("lifetrack.log"))

stats = StatsHandler.new
router.register(stats)

# router.register(SlackHandler.new)   # bonus: one line, nothing else changes

# Stats fires on exit — the menu loop never calls it.
at_exit { stats.summary }

OPTIONS = [
  ["work",     "Log a work session"],
  ["study",    "Log a study session"],
  ["exercise", "Log an exercise session"],
  ["meal",     "Log a meal"]
].freeze

EXIT_CHOICE = OPTIONS.length + 1

loop do
  puts
  puts "=== LifeTrack ==="
  OPTIONS.each_with_index { |(_type, label), i| puts "#{i + 1}. #{label}" }
  puts "#{EXIT_CHOICE}. Exit"
  puts
  print "Choose an option: "

  input = gets
  break if input.nil?            # Ctrl-D / end of input
  choice = input.chomp.to_i
  break if choice == EXIT_CHOICE

  if choice < 1 || choice > OPTIONS.length
    puts "Invalid option."
    next
  end

  type = OPTIONS[choice - 1][0]
  print "Description: "
  description = gets.chomp
  print "Duration (minutes): "
  duration = gets.chomp.to_i

  timestamp = Time.now.strftime("%Y-%m-%d %H:%M")

  puts
  router.dispatch(Event.new(type, description, duration, timestamp))
  puts "✓ Event logged."
end

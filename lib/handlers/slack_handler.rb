require_relative "../handler"

# Bonus (Architect's Test): a Slack notification output.
# Adding it touched ZERO existing files except one wiring line in lifetrack.rb.
# The router and the Handler interface were never opened — that is Open/Closed.
class SlackHandler < Handler
  def handle(event)
    puts "📨 Slack: #{event.type.upcase} logged — #{event.description}"
  end
end

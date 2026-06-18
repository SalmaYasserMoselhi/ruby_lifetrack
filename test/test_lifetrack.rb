require "minitest/autorun"
require "tempfile"

require_relative "../lib/event"
require_relative "../lib/handler"
require_relative "../lib/event_router"
require_relative "../lib/handlers/console_handler"
require_relative "../lib/handlers/file_handler"
require_relative "../lib/handlers/stats_handler"

# A throwaway output that records what it receives.
# It is NOT a Handler subclass on purpose — proving the router only needs
# the #handle contract, never a specific class (Dependency Inversion / Liskov).
class SpyHandler
  attr_reader :received

  def initialize
    @received = []
  end

  def handle(event)
    @received << event
  end
end

def sample_event(type: "study", duration: 45)
  Event.new(type, "Deep work", duration, "2026-06-03 14:51")
end

# Requirement: one dispatched event triggers EVERY registered output.
class EventRouterTest < Minitest::Test
  def test_dispatch_notifies_all_registered_handlers
    a, b, c = SpyHandler.new, SpyHandler.new, SpyHandler.new
    router = EventRouter.new
    router.register(a)
    router.register(b)
    router.register(c)

    event = sample_event
    router.dispatch(event)

    assert_equal [event], a.received
    assert_equal [event], b.received
    assert_equal [event], c.received
  end
end

# Requirement: the interface fails loudly if an output forgets to implement it.
class HandlerContractTest < Minitest::Test
  def test_base_handler_raises_not_implemented
    forgot = Class.new(Handler).new
    assert_raises(NotImplementedError) { forgot.handle(sample_event) }
  end
end

# Requirement: the console output renders the event in the expected format.
class ConsoleHandlerTest < Minitest::Test
  def test_prints_formatted_event_line
    out, _err = capture_io { ConsoleHandler.new.handle(sample_event) }
    assert_equal "[2026-06-03 14:51] STUDY — Deep work (45 min)\n", out
  end
end

# Requirement: the file output persists each event as a line.
class FileHandlerTest < Minitest::Test
  def test_appends_event_line_to_file
    file = Tempfile.new("lifetrack")
    begin
      handler = FileHandler.new(file.path)
      handler.handle(sample_event)
      handler.handle(sample_event(type: "work", duration: 30))

      lines = File.readlines(file.path)
      assert_equal 2, lines.length
      assert_includes lines[0], "STUDY — Deep work (45 min)"
      assert_includes lines[1], "WORK — Deep work (30 min)"
    ensure
      file.close
      file.unlink
    end
  end
end

# Requirement: stats accumulates per-type counts and total minutes.
class StatsHandlerTest < Minitest::Test
  def test_summary_reports_counts_and_total
    stats = StatsHandler.new
    stats.handle(sample_event(type: "study", duration: 45))
    stats.handle(sample_event(type: "study", duration: 30))
    stats.handle(sample_event(type: "work",  duration: 60))

    out, _err = capture_io { stats.summary }

    assert_includes out, "Study: 2"
    assert_includes out, "Work: 1"
    assert_includes out, "Total time: 135 min"
  end
end

# LifeTrack

A small CLI that logs life events (work, study, exercise, meals) and fans each
one out to a pluggable pipeline of outputs. Built for Phase 3 of the Ruby lab.

## Run

```bash
ruby lifetrack.rb
```

Pick an option, type a description and a duration. Every logged event is sent to
all registered outputs at once. On exit, a session summary is printed.

## Test

Uses Ruby's built-in `minitest` — no gems needed.

```bash
ruby test/test_lifetrack.rb
```

## Structure

```
lifetrack.rb                      entry point: menu + wiring (the only file that names concrete outputs)
lib/
  event.rb                        Event — pure data carrier
  handler.rb                      Handler — the one-method shared interface
  event_router.rb                 EventRouter — Observer; knows only the interface
  handlers/
    console_handler.rb            prints the event
    file_handler.rb               appends the event to lifetrack.log
    stats_handler.rb              accumulates totals; summary fires on exit
    slack_handler.rb              bonus: Slack output (proves Open/Closed)
test/
  test_lifetrack.rb               unit tests, one per requirement
```

## Patterns

- **Observer** — `EventRouter` notifies every registered handler on `dispatch`.
- **Strategy** — each handler is a swappable algorithm behind the same `#handle`.

## Design answers

**What data does one event carry?** `type`, `description`, `duration` (minutes),
`timestamp`. Nothing about how it is shown or stored — that is each output's job.

**Print AND write to a file at the same time, without one class doing both?**
The router holds a list of handlers. `ConsoleHandler` and `FileHandler` are
separate classes; `dispatch` calls both. Neither knows the other exists.

**The one thing every output has in common?** A `handle(event)` method — the
`Handler` interface. That is all the router ever calls.

**If adding an output meant editing the router, which principle breaks?**
Open/Closed. The architecture avoids it: the router depends only on the `Handler`
abstraction, so a new output is a new subclass + one `register` line — the router
file is never reopened.

## SOLID self-check

- **S** — each handler has one job; `lifetrack.rb` holds the menu logic, the
  router holds none.
- **O** — the Slack output was added as one new file + one wiring line; the
  router was not touched.
- **L** — any handler can be swapped for another in the registered list and the
  router still works.
- **I** — `Handler` has exactly one method; no output implements anything unused.
- **D** — open `lib/event_router.rb` and search for a concrete handler name: zero
  results.

## Bonus — the Architect's Test (Slack)

1. **Name / location:** `SlackHandler` in `lib/handlers/slack_handler.rb`.
2. **One method:** `handle(event)`.
3. **Existing files to open:** only `lifetrack.rb` (one `register` line).
4. **Does that list include the router or the interface?** No. Open/Closed and
   Dependency Inversion both hold. To enable it, uncomment the two Slack lines in
   `lifetrack.rb`.

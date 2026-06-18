# Observer: keeps a list of handlers and notifies all of them on every dispatch.
# It depends only on the #handle contract and never names a concrete output,
# so a new output is added by registering it here at runtime, not by editing this file.
class EventRouter
  def initialize
    @handlers = []
  end

  def register(handler)
    @handlers << handler
    self
  end

  def dispatch(event)
    @handlers.each { |handler| handler.handle(event) }
  end
end

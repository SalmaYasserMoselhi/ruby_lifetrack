# The shared interface every output must satisfy.
# Ruby has no `abstract` keyword, so the contract is enforced at runtime:
# any subclass that forgets to override #handle hits this line and fails loudly.
class Handler
  def handle(event)
    raise NotImplementedError, "#{self.class} must implement #handle(event)"
  end
end

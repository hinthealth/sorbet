# typed: strong

class LambdaArgumentStrong
  extend T::Sig

  sig { params(untyped: T.untyped).void }
  def self.call_on_untyped(untyped)
    untyped.run(->(x) { x })
    #       ^^^ error: Call to method `run` on `T.untyped`
    #                   ^ error: Value returned from block is `T.untyped`
  end
end

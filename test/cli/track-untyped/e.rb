# typed: true

class LambdaArgumentUntyped
  extend T::Sig

  sig { params(value: Integer, fn: T.proc.params(x: Integer).void).void }
  def self.take(value, fn:); end

  sig { params(untyped: T.untyped).void }
  def self.pass_untyped(untyped)
    take(untyped, fn: ->(x) { x.even? })
  end
end

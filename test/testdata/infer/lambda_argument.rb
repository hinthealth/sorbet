# typed: strict

class LambdaArgument
  extend T::Sig

  class Cols
    extend T::Sig

    sig { returns(Integer) }
    def id = 1
  end

  module Columned
    extend T::Generic
    C = type_member(:out)
  end

  module Target
    extend T::Generic
    extend Columned
    C = type_template(:out) { { fixed: Cols } }
  end

  class Box
    extend T::Sig
    extend T::Generic
    Elem = type_member

    sig { params(fn: T.proc.params(e: Elem).void).void }
    def each_with(fn); end
  end

  sig { params(order: T.proc.params(c: Cols).returns(Integer)).void }
  def initialize(order:); end

  sig { params(order: T.proc.params(c: Cols).returns(Integer)).void }
  def self.keyword(order:); end

  sig { params(order: T.proc.params(c: Cols).returns(Integer)).void }
  def self.positional(order); end

  sig { params(prefix: String, order: T.proc.params(c: Cols).returns(Integer)).void }
  def self.after(prefix, order); end

  sig { params(order: T.nilable(T.proc.params(c: Cols).returns(Integer))).void }
  def self.nilable(order: nil); end

  sig { params(order: Proc).void }
  def self.any_proc(order); end

  sig do
    type_parameters(:C)
      .params(target: Columned[T.type_parameter(:C)], order: T.proc.params(c: T.type_parameter(:C)).returns(Integer))
      .void
  end
  def self.generic(target, order:); end

  keyword(order: -> { it.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`
  keyword(order: -> { _1.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`
  keyword(order: ->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`
  keyword(order: ->(c) { c.id })
  keyword(order: ->(c) { c.to_s }) # error: Expected `Integer` but found `String` for block result type

  positional(->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`
  after("x", ->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`
  nilable(order: ->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`

  any_proc(->(c) do
    T.reveal_type(c) # error: Revealed type: `T.untyped`
  end)

  generic(Target, order: ->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`

  Box[String].new.each_with(->(e) do
    T.reveal_type(e) # error: Revealed type: `String`
  end)

  sig { void }
  def self.implicit_self
    keyword(order: ->(c) do
      T.reveal_type(c) # error: Revealed type: `LambdaArgument::Cols`
      c.id
    end)
  end
end

LambdaArgument.new(order: ->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`

LambdaArgument.keyword(order: ->(a, b) { 1 })
#                             ^^^^^^^^^^^^^^ error: Expected `T.proc.params(arg0: LambdaArgument::Cols).returns(Integer)` but found

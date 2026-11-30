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

  sig { params(prefix: String, rest: T.proc.params(c: Cols).void).void }
  def self.rest(prefix, *rest); end

  sig { params(prefix: String, order: T.proc.params(c: Cols).void).void }
  def self.optional(prefix = "", order = ->(c) {}); end

  sig { params(rest: String, order: T.proc.params(c: Cols).void).void }
  def self.required_after_rest(*rest, order); end

  sig do
    type_parameters(:U)
      .params(fn: T.proc.params(c: Cols).returns(T.type_parameter(:U)))
      .returns(T.type_parameter(:U))
  end
  def self.map_cols(fn) = fn.call(Cols.new)

  sig do
    type_parameters(:U)
      .params(fn: T.proc.params(x: T.type_parameter(:U)).void, val: T.type_parameter(:U))
      .void
  end
  def self.solved_later(fn:, val:); end

  sig do
    type_parameters(:U)
      .params(val: T.type_parameter(:U), fn: T.proc.params(x: Integer).returns(T.type_parameter(:U)))
      .returns(T.type_parameter(:U))
  end
  def self.map_with(val, fn) = val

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
  keyword(order: ->(c) { c.to_s })
  #              ^^^^^^^^^^^^^^^^ error: Expected `T.proc.params(arg0: LambdaArgument::Cols).returns(Integer)` but found `T.proc.params(arg0: LambdaArgument::Cols).returns(String)` for argument `order`

  positional(->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`
  after("x", ->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`
  nilable(order: ->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`

  any_proc(->(c) do
    T.reveal_type(c) # error: Revealed type: `T.untyped`
  end)

  rest("x", ->(c) { c.id }, ->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`
  optional("x", ->(c) { c.idx }) # error: Method `idx` does not exist on `LambdaArgument::Cols`
  required_after_rest("x", ->(c) do # error: Expected `String` but found `T.proc.params(arg0: T.untyped).returns(T.untyped)` for argument `rest`
    T.reveal_type(c) # error: Revealed type: `T.untyped`
  end)

  T.reveal_type(map_cols(->(c) { c.id.to_s })) # error: Revealed type: `String`
  solved_later(fn: ->(x) do
    T.reveal_type(x) # error: Revealed type: `T.untyped`
  end, val: 1)
  T.reveal_type(map_with(1, ->(x) { x.to_s })) # error: Revealed type: `T.any(Integer, String)`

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
#                             ^^^^^^^^^^^^^^ error: Expected `T.proc.params(arg0: LambdaArgument::Cols).returns(Integer)` but found `T.proc.params(arg0: T.untyped, arg1: T.untyped).returns(Integer)` for argument `order`

class LambdaArgumentUnion
  extend T::Sig

  sig { params(fn: T.proc.params(x: Integer).void).void }
  def take(fn); end
end

class LambdaArgumentOther
  extend T::Sig

  sig { params(fn: T.proc.params(x: String).void).void }
  def take(fn); end
end

T.let(LambdaArgumentUnion.new, T.any(LambdaArgumentUnion, LambdaArgumentOther)).take(->(x) do
  T.reveal_type(x) # error: Revealed type: `T.untyped`
end)

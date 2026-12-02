# typed: strict

class LambdaReturnRbiSig
  extend T::Sig

  sig { returns(T.proc.params(x: Integer).returns(String)) }
  def labeled; end

  sig { returns(T.proc.params(x: Integer).returns(String)) }
  def after_statements; end

  sig { returns(T.proc.params(x: Integer).returns(String)) }
  def wrong_return; end
end

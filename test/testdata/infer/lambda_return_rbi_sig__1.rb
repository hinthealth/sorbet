# typed: strict

class LambdaReturnRbiSig
  def labeled
    ->(x) do
      T.reveal_type(x) # error: Revealed type: `Integer`
      x.to_s
    end
  end

  def after_statements
    prefix = "n"
    ->(x) { "#{prefix}#{x.idx}" } # error: Method `idx` does not exist on `Integer`
  end

  def wrong_return
    ->(x) { x } # error: Expected `T.proc.params(arg0: Integer).returns(String)` but found `T.proc.params(arg0: Integer).returns(Integer)` for method result type
  end
end

///|
/// Inspired by Haskell's Either and Rust's either library, this enum represents a value that can be one of two types.
#derive(Debug, Eq, Hash)
pub(all) enum Either[L, R] {
  Left(L)
  Right(R)
}

///|
pub impl[L : Show, R : Show] Show for Either[L, R] with fn output(self, logger) {
  match self {
    Left(l) => {
      logger.write_string("Left(")
      logger.write_object(l)
      logger.write_string(")")
    }
    Right(r) => {
      logger.write_string("Right(")
      logger.write_object(r)
      logger.write_string(")")
    }
  }
}

///|
/// Creates a new Left variant of Either.
///
/// ```mbt check
/// test {
///   let left : @either.Either[Int32, String] = @either.left(123)
///   assert_true(left is Left(123))
/// }
/// ```
pub fn[L, R] left(l : L) -> Either[L, R] {
  Left(l)
}

///|
/// Creates a new Right variant of Either.
///
/// ```mbt check
/// test {
///   let right : @either.Either[Int32, String] = @either.right("hello")
///   assert_true(right is Right("hello"))
/// }
/// ```
pub fn[L, R] right(r : R) -> Either[L, R] {
  Right(r)
}

///|
/// Converts an `Option[L]` to `Either[L, R]`, placing the value in the Left variant.
/// Aborts if the option is None.
///
/// ```mbt check
/// test {
///   let some_value : Int32? = Some(42)
///   let result : @either.Either[Int32, Unit] = @either.from_option_left(
///     some_value,
///   )
///   assert_true(result is Left(42))
/// }
/// ```
pub fn[L, R] from_option_left(v : L?) -> Either[L, R] {
  match v {
    Some(l) => Left(l)
    None => abort("Cannot create Either from None")
  }
}

///|
/// Converts an `Option[R]` to `Either[L, R]`, placing the value in the Right variant.
/// Aborts if the option is None.
///
/// ```mbt check
/// test {
///   let some_value : String? = Some("hello")
///   let result : @either.Either[Unit, String] = @either.from_option_right(
///     some_value,
///   )
///   assert_true(result is Right("hello"))
/// }
/// ```
pub fn[L, R] from_option_right(v : R?) -> Either[L, R] {
  match v {
    Some(r) => Right(r)
    None => abort("Cannot create Either from None")
  }
}

///|
/// Converts an `Option[L]` to `Either[L, R]`, placing the value in the Left variant.
/// If the option is None, returns Right with the provided default value.
///
/// ```mbt check
/// test {
///   let some_value : Int32? = Some(42)
///   let result = @either.from_option_left_or(some_value, "default")
///   assert_true(result is Left(42))
///
///   let none_value : Int32? = None
///   let result2 = @either.from_option_left_or(none_value, "default")
///   assert_true(result2 is Right("default"))
/// }
/// ```
pub fn[L, R] from_option_left_or(v : L?, default : R) -> Either[L, R] {
  match v {
    Some(l) => Left(l)
    None => Right(default)
  }
}

///|
/// Converts an `Option[R]` to `Either[L, R]`, placing the value in the Right variant.
/// If the option is None, returns Left with the provided default value.
///
/// ```mbt check
/// test {
///   let some_value : String? = Some("hello")
///   let result = @either.from_option_right_or(some_value, 42)
///   assert_true(result is Right("hello"))
///
///   let none_value : String? = None
///   let result2 = @either.from_option_right_or(none_value, 42)
///   assert_true(result2 is Left(42))
/// }
/// ```
pub fn[L, R] from_option_right_or(v : R?, default : L) -> Either[L, R] {
  match v {
    Some(r) => Right(r)
    None => Left(default)
  }
}

///|
/// Converts an `Option[L]` to `Either[L, R]`, placing the value in the Left variant.
/// If the option is None, returns Right with the result of calling the provided function.
///
/// ```mbt check
/// test {
///   let some_value : Int32? = Some(42)
///   let result = @either.from_option_left_or_else(some_value, () => "computed")
///   assert_true(result is Left(42))
///
///   let none_value : Int32? = None
///   let result2 = @either.from_option_left_or_else(none_value, () => "computed")
///   assert_true(result2 is Right("computed"))
/// }
/// ```
pub fn[L, R] from_option_left_or_else(
  v : L?,
  f : () -> R raise?,
) -> Either[L, R] raise? {
  match v {
    Some(l) => Left(l)
    None => Right(f())
  }
}

///|
/// Converts an `Option[R]` to `Either[L, R]`, placing the value in the Right variant.
/// If the option is None, returns Left with the result of calling the provided function.
///
/// ```mbt check
/// test {
///   let some_value : String? = Some("hello")
///   let result = @either.from_option_right_or_else(some_value, () => 42)
///   assert_true(result is Right("hello"))
///
///   let none_value : String? = None
///   let result2 = @either.from_option_right_or_else(none_value, () => 42)
///   assert_true(result2 is Left(42))
/// }
/// ```
pub fn[L, R] from_option_right_or_else(
  v : R?,
  f : () -> L raise?,
) -> Either[L, R] raise? {
  match v {
    Some(r) => Right(r)
    None => Left(f())
  }
}

///|
/// Converts a `Result[R, L]` to `Either[L, R]`.
/// Success values become Right, error values become Left.
///
/// ```mbt check
/// test {
///   let ok_result : Result[String, Int32] = Ok("success")
///   let either_ok = @either.from_result(ok_result)
///   assert_true(either_ok is Right("success"))
///
///   let err_result : Result[String, Int32] = Err(404)
///   let either_err = @either.from_result(err_result)
///   assert_true(either_err is Left(404))
/// }
/// ```
pub fn[L, R] from_result(r : Result[R, L]) -> Either[L, R] {
  match r {
    Ok(v) => Right(v)
    Err(e) => Left(e)
  }
}

///|
/// Returns true if the Either is a Left variant.
///
/// ```mbt check
/// test {
///   let values : Array[@either.Either[Int32, String]] = [
///     Left(1),
///     Right("two"),
///     Left(3),
///   ]
///   assert_true(values[0].is_left())
///   assert_false(values[1].is_left())
///   assert_true(values[2].is_left())
///
///   // Note: use `is` may be better.
///   assert_true(values[0] is Left(_))
///   assert_false(values[1] is Left(_))
///   assert_true(values[2] is Left(_))
/// }
/// ```
pub fn[L, R] Either::is_left(self : Self[L, R]) -> Bool {
  match self {
    Left(_) => true
    Right(_) => false
  }
}

///|
/// Returns true if the Either is a Right variant.
///
/// ```mbt check
/// test {
///   let values : Array[@either.Either[Int32, String]] = [
///     Left(1),
///     Right("two"),
///     Left(3),
///   ]
///   assert_false(values[0].is_right())
///   assert_true(values[1].is_right())
///   assert_false(values[2].is_right())
///
///   // Note: use `is` may be better.
///   assert_false(values[0] is Right(_))
///   assert_true(values[1] is Right(_))
///   assert_false(values[2] is Right(_))
/// }
/// ```
pub fn[L, R] Either::is_right(self : Self[L, R]) -> Bool {
  match self {
    Left(_) => false
    Right(_) => true
  }
}

///|
/// Convert the left side of `Either[L, R]` to an `Option[L]`.
///
/// ```mbt check
/// test {
///   let values : Array[@either.Either[Int32, String]] = [
///     Left(1),
///     Right("two"),
///     Left(3),
///   ]
///   assert_true(values[0].left() is Some(_))
///   assert_true(values[1].left() is None)
///   assert_true(values[2].left() is Some(_))
/// }
/// ```
pub fn[L, R] Either::left(self : Self[L, R]) -> L? {
  match self {
    Left(l) => Some(l)
    Right(_) => None
  }
}

///|
/// Convert the right side of `Either[L, R]` to an `Option[R]`.
/// 
/// ```mbt check
/// test {
///   let values : Array[@either.Either[Int32, String]] = [
///     Left(1),
///     Right("two"),
///     Left(3),
///   ]
///   assert_true(values[0].right() is None)
///   assert_true(values[1].right() is Some(_))
///   assert_true(values[2].right() is None)
/// }
/// ```
pub fn[L, R] Either::right(self : Self[L, R]) -> R? {
  match self {
    Left(_) => None
    Right(r) => Some(r)
  }
}

///|
/// Converts an `Either[L, R]` to `Result[R, L]`.
/// Right values become Ok, Left values become Err.
///
/// ```mbt check
/// test {
///   let right_value : @either.Either[String, Int32] = Right(42)
///   let result_ok = right_value.to_result()
///   assert_true(result_ok is Ok(42))
///
///   let left_value : @either.Either[String, Int32] = Left("error")
///   let result_err = left_value.to_result()
///   assert_true(result_err is Err("error"))
/// }
/// ```
pub fn[L, R] Either::to_result(self : Self[L, R]) -> Result[R, L] {
  match self {
    Left(l) => Err(l)
    Right(r) => Ok(r)
  }
}

///|
/// Unwraps the Left value from an Either.
/// Aborts if the Either is a Right variant.
///
/// ```mbt check
/// test {
///   let left_value : @either.Either[Int32, String] = Left(42)
///   let unwrapped = left_value.left_unwrap()
///   assert_eq(unwrapped, 42)
/// }
/// ```
#alias(unwrap_left)
pub fn[L, R] Either::left_unwrap(self : Self[L, R]) -> L {
  match self {
    Left(l) => l
    Right(_) => abort("Either::unwrap_left called on Right value")
  }
}

///|
/// Unwraps the Right value from an Either.
/// Aborts if the Either is a Left variant.
///
/// ```mbt check
/// test {
///   let right_value : @either.Either[Int32, String] = Right("hello")
///   let unwrapped = right_value.right_unwrap()
///   assert_eq(unwrapped, "hello")
/// }
/// ```
#alias(unwrap_right)
pub fn[L, R] Either::right_unwrap(self : Self[L, R]) -> R {
  match self {
    Left(_) => abort("Either::unwrap_right called on Left value")
    Right(r) => r
  }
}

///|
/// Returns the Left value if present, otherwise returns the provided default.
///
/// ```mbt check
/// test {
///   let left_value : @either.Either[Int32, String] = Left(42)
///   assert_eq(left_value.left_or(0), 42)
///
///   let right_value : @either.Either[Int32, String] = Right("hello")
///   assert_eq(right_value.left_or(0), 0)
/// }
/// ```
pub fn[L, R] Either::left_or(self : Self[L, R], default : L) -> L {
  match self {
    Left(l) => l
    Right(_) => default
  }
}

///|
/// Returns the Right value if present, otherwise returns the provided default.
///
/// ```mbt check
/// test {
///   let right_value : @either.Either[Int32, String] = Right("hello")
///   assert_eq(right_value.right_or("default"), "hello")
///
///   let left_value : @either.Either[Int32, String] = Left(42)
///   assert_eq(left_value.right_or("default"), "default")
/// }
/// ```
pub fn[L, R] Either::right_or(self : Self[L, R], default : R) -> R {
  match self {
    Left(_) => default
    Right(r) => r
  }
}

///|
/// Returns the Left value if present, otherwise returns the result of calling the provided function.
///
/// ```mbt check
/// test {
///   let left_value : @either.Either[Int32, String] = Left(42)
///   assert_eq(left_value.left_or_else(() => 0), 42)
///
///   let right_value : @either.Either[Int32, String] = Right("hello")
///   assert_eq(right_value.left_or_else(() => 100), 100)
/// }
/// ```
pub fn[L, R] Either::left_or_else(
  self : Self[L, R],
  f : () -> L raise?,
) -> L raise? {
  match self {
    Left(l) => l
    Right(_) => f()
  }
}

///|
/// Returns the Right value if present, otherwise returns the result of calling the provided function.
///
/// ```mbt check
/// test {
///   let right_value : @either.Either[Int32, String] = Right("hello")
///   assert_eq(right_value.right_or_else(() => "default"), "hello")
///
///   let left_value : @either.Either[Int32, String] = Left(42)
///   assert_eq(left_value.right_or_else(() => "computed"), "computed")
/// }
/// ```
pub fn[L, R] Either::right_or_else(
  self : Self[L, R],
  f : () -> R raise?,
) -> R raise? {
  match self {
    Left(_) => f()
    Right(r) => r
  }
}

///|
/// Returns the Left value if present, otherwise aborts with the provided message.
///
/// ```mbt check
/// test {
///   let left_value : @either.Either[Int32, String] = Left(42)
///   let unwrapped = left_value.expect_left("Expected left value")
///   assert_eq(unwrapped, 42)
/// }
/// ```
pub fn[L, R] Either::expect_left(self : Self[L, R], msg : String) -> L {
  match self {
    Left(l) => l
    Right(_) => abort(msg)
  }
}

///|
/// Returns the Right value if present, otherwise aborts with the provided message.
///
/// ```mbt check
/// test {
///   let right_value : @either.Either[Int32, String] = Right("hello")
///   let unwrapped = right_value.expect_right("Expected right value")
///   assert_eq(unwrapped, "hello")
/// }
/// ```
pub fn[L, R] Either::expect_right(self : Self[L, R], msg : String) -> R {
  match self {
    Left(_) => abort(msg)
    Right(r) => r
  }
}

///|
/// Convert `Either[L, R]` to `Either[R, L]`.
///
/// ```mbt check
/// test {
///   let left : @either.Either[Int32, Unit] = Left(123)
///   assert_true(left.flip() is Right(123))
///
///   let right : @either.Either[Unit, String] = Right("hello")
///   assert_true(right.flip() is Left("hello"))
/// }
/// ```
pub fn[L, R] Either::flip(self : Self[L, R]) -> Self[R, L] {
  match self {
    Left(l) => Right(l)
    Right(r) => Left(r)
  }
}

///|
/// Apply the function `f` on the value in the `Left` variant, if it is present
/// rewrapping the result in `Left`.
///
/// ```mbt check
/// test {
///   let left : @either.Either[Int32, Unit] = Left(123)
///   let new_left = left.map_left(x => x + 1)
///   assert_true(new_left is Left(124))
///
///   let right : @either.Either[Int32, String] = Right("hello")
///   let new_right = right.map_left(x => x + 1)
///   assert_true(new_right is Right("hello"))
/// }
/// ```
pub fn[L, R, U] Either::map_left(
  self : Self[L, R],
  f : (L) -> U raise?,
) -> Self[U, R] raise? {
  match self {
    Left(l) => Left(f(l))
    Right(r) => Right(r)
  }
}

///|
/// Apply the function `f` on the value in the `Right` variant, if it is present
/// rewrapping the result in `Right`.
///
/// ```mbt check
/// test {
///   let left : @either.Either[Int32, String] = Left(123)
///   let new_left = left.map_right(x => x + " world")
///   assert_true(new_left is Left(123))
///
///   let right : @either.Either[Unit, String] = Right("hello")
///   let new_right = right.map_right(x => x + " world")
///   assert_true(new_right is Right("hello world"))
/// }
/// ```
pub fn[L, R, U] Either::map_right(
  self : Self[L, R],
  f : (R) -> U raise?,
) -> Self[L, U] raise? {
  match self {
    Left(l) => Left(l)
    Right(r) => Right(f(r))
  }
}

///|
/// Apply the function `f` to the value in either the Left or Right variant
/// when both variants have the same type.
///
/// ```mbt check
/// test {
///   let left : @either.Either[Int32, Int32] = Left(5)
///   let new_left = left.map(x => x * 2)
///   assert_true(new_left is Left(10))
///
///   let right : @either.Either[Int32, Int32] = Right(5)
///   let new_right = right.map(x => x * 2)
///   assert_true(new_right is Right(10))
/// }
/// ```
pub fn[T] Either::map(
  self : Self[T, T],
  f : (T) -> T raise?,
) -> Self[T, T] raise? {
  match self {
    Left(l) => Left(f(l))
    Right(r) => Right(f(r))
  }
}

///|
/// Apply the functions `f` and `g` to the `Left` and `Right` variants respectively.
///
/// This is equivalent to [bimap](https://hackage.haskell.org/package/base/docs/Data-Either.html#v:bimap) in Haskell.
///
/// ```mbt check
/// test {
///   let left : @either.Either[Int32, String] = Left(123)
///   let new_left = left.map_either(x => x + 1, s => s + " world")
///   assert_true(new_left is Left(124))
///
///   let right : @either.Either[Int32, String] = Right("hello")
///   let new_right = right.map_either(x => x + 1, s => s + " world")
///   assert_true(new_right is Right("hello world"))
/// }
/// ```
#alias(bimap)
pub fn[L, ML, R, MR] Either::map_either(
  self : Self[L, R],
  fl : (L) -> ML raise?,
  fr : (R) -> MR raise?,
) -> Self[ML, MR] raise? {
  match self {
    Left(l) => Left(fl(l))
    Right(r) => Right(fr(r))
  }
}

///|
/// Case analysis for Either. Applies the first function to Left values and 
/// the second function to Right values, returning the result.
///
/// ```mbt check
/// test {
///   let left : @either.Either[Int32, String] = Left(42)
///   let result1 = left.either(x => x * 2, s => s.length())
///   assert_eq(result1, 84)
///
///   let right : @either.Either[Int32, String] = Right("hello")
///   let result2 = right.either(x => x * 2, s => s.length())
///   assert_eq(result2, 5)
/// }
/// ```
pub fn[L, R, T] Either::either(
  self : Self[L, R],
  fl : (L) -> T raise?,
  fr : (R) -> T raise?,
) -> T raise? {
  match self {
    Left(l) => fl(l)
    Right(r) => fr(r)
  }
}

///|
/// Applies a function to the Left value if present, returning the result.
/// If the Either is Right, returns the Right value unchanged.
/// This is a monadic bind operation for the Left side.
///
/// ```mbt check
/// test {
///   let left : @either.Either[Int32, String] = Left(5)
///   let result = left.left_and_then(x => {
///     if x > 0 {
///       Left(x * 2)
///     } else {
///       Right("negative")
///     }
///   })
///   assert_true(result is Left(10))
///
///   let right : @either.Either[Int32, String] = Right("hello")
///   let result = right.left_and_then(x => Left(x * 2))
///   assert_true(result is Right("hello"))
/// }
/// ```
pub fn[L, R, S] Either::left_and_then(
  self : Self[L, R],
  f : (L) -> Either[S, R] raise?,
) -> Either[S, R] raise? {
  match self {
    Left(l) => f(l)
    Right(r) => Right(r)
  }
}

///|
/// Applies a function to the Right value if present, returning the result.
/// If the Either is Left, returns the Left value unchanged.
/// This is a monadic bind operation for the Right side.
///
/// ```mbt check
/// test {
///   let right : @either.Either[String, Int32] = Right(5)
///   let result = right.right_and_then(x => {
///     if x > 0 {
///       Right(x * 2)
///     } else {
///       Left("negative")
///     }
///   })
///   assert_true(result is Right(10))
///
///   let left : @either.Either[String, Int32] = Left("error")
///   let result2 = left.right_and_then(x => Right(x * 2))
///   assert_true(result2 is Left("error"))
/// }
/// ```
pub fn[L, R, S] Either::right_and_then(
  self : Self[L, R],
  f : (R) -> Either[L, S] raise?,
) -> Either[L, S] raise? {
  match self {
    Left(l) => Left(l)
    Right(r) => f(r)
  }
}

///|
/// Factors out None values from an Either containing Options.
/// If either side is None, returns None. Otherwise, returns Some with the Either containing the unwrapped values.
///
/// ```mbt check
/// test {
///   let left_some : @either.Either[Int32?, String?] = Left(Some(42))
///   let result1 = left_some.factor_none()
///   assert_true(result1 is Some(Left(42)))
///
///   let left_none : @either.Either[Int32?, String?] = Left(None)
///   let result2 = left_none.factor_none()
///   assert_true(result2 is None)
///
///   let right_some : @either.Either[Int32?, String?] = Right(Some("hello"))
///   let result3 = right_some.factor_none()
///   assert_true(result3 is Some(Right("hello")))
/// }
/// ```
pub fn[L, R] Either::factor_none(self : Self[L?, R?]) -> Either[L, R]? {
  match self {
    Left(Some(l)) => Some(Left(l))
    Left(None) => None
    Right(Some(r)) => Some(Right(r))
    Right(None) => None
  }
}

///|
/// Factors out error values from an Either containing Results with the same error type.
/// If either side is an Err, returns Err with that error. Otherwise, returns Ok with the Either containing the unwrapped values.
///
/// ```mbt check
/// test {
///   let left_ok : @either.Either[Result[Int32, String], Result[Bool, String]] = Left(
///     Ok(42),
///   )
///   let result1 = left_ok.factor_err()
///   assert_true(result1 is Ok(Left(42)))
///
///   let left_err : @either.Either[Result[Int32, String], Result[Bool, String]] = Left(
///     Err("error"),
///   )
///   let result2 = left_err.factor_err()
///   assert_true(result2 is Err("error"))
///
///   let right_ok : @either.Either[Result[Int32, String], Result[Bool, String]] = Right(
///     Ok(true),
///   )
///   let result3 = right_ok.factor_err()
///   assert_true(result3 is Ok(Right(true)))
/// }
/// ```
pub fn[L, R, E] Either::factor_err(
  self : Self[Result[L, E], Result[R, E]],
) -> Result[Either[L, R], E] {
  match self {
    Left(Ok(l)) => Ok(Left(l))
    Left(Err(e)) => Err(e)
    Right(Ok(r)) => Ok(Right(r))
    Right(Err(e)) => Err(e)
  }
}

///|
/// Factors out Ok values from an Either containing Results with the same Ok type.
/// If either side is Ok, returns Ok with that value. Otherwise, returns Err with Either containing the error values.
///
/// ```mbt check
/// test {
///   let left_ok : @either.Either[Result[Int32, String], Result[Int32, Bool]] = Left(
///     Ok(42),
///   )
///   let result1 = left_ok.factor_ok()
///   assert_true(result1 is Ok(42))
///
///   let left_err : @either.Either[Result[Int32, String], Result[Int32, Bool]] = Left(
///     Err("error"),
///   )
///   let result2 = left_err.factor_ok()
///   assert_true(result2 is Err(Left("error")))
///
///   let right_err : @either.Either[Result[Int32, String], Result[Int32, Bool]] = Right(
///     Err(false),
///   )
///   let result3 = right_err.factor_ok()
///   assert_true(result3 is Err(Right(false)))
/// }
/// ```
pub fn[T, L, R] Either::factor_ok(
  self : Self[Result[T, L], Result[T, R]],
) -> Result[T, Either[L, R]] {
  match self {
    Left(Ok(t)) => Ok(t)
    Left(Err(l)) => Err(Left(l))
    Right(Ok(t)) => Ok(t)
    Right(Err(r)) => Err(Right(r))
  }
}

///|
/// Factors out the first element from an Either containing tuples with the same first type.
/// Returns a tuple with the common first element and an Either containing the second elements.
///
/// ```mbt check
/// test {
///   let left_pair : @either.Either[(Int32, String), (Int32, Bool)] = Left(
///     (42, "hello"),
///   )
///   let result1 = left_pair.factor_first()
///   assert_eq(result1.0, 42)
///   assert_true(result1.1 is Left("hello"))
///
///   let right_pair : @either.Either[(Int32, String), (Int32, Bool)] = Right(
///     (42, true),
///   )
///   let result2 = right_pair.factor_first()
///   assert_eq(result2.0, 42)
///   assert_true(result2.1 is Right(true))
/// }
/// ```
pub fn[T, L, R] Either::factor_first(
  self : Self[(T, L), (T, R)],
) -> (T, Self[L, R]) {
  match self {
    Left((t, l)) => (t, Left(l))
    Right((t, r)) => (t, Right(r))
  }
}

///|
/// Factors out the second element from an Either containing tuples with the same second type.
/// Returns a tuple with an Either containing the first elements and the common second element.
///
/// ```mbt check
/// test {
///   let left_pair : @either.Either[(String, Int32), (Bool, Int32)] = Left(
///     ("hello", 42),
///   )
///   let result1 = left_pair.factor_second()
///   assert_true(result1.0 is Left("hello"))
///   assert_eq(result1.1, 42)
///
///   let right_pair : @either.Either[(String, Int32), (Bool, Int32)] = Right(
///     (true, 42),
///   )
///   let result2 = right_pair.factor_second()
///   assert_true(result2.0 is Right(true))
///   assert_eq(result2.1, 42)
/// }
/// ```
pub fn[T, L, R] Either::factor_second(
  self : Self[(L, T), (R, T)],
) -> (Self[L, R], T) {
  match self {
    Left((l, t)) => (Left(l), t)
    Right((r, t)) => (Right(r), t)
  }
}

///|
/// Partitions an array of Either values into separate arrays of Left and Right values.
/// Returns a tuple containing an array of all Left values and an array of all Right values.
///
/// ```mbt check
/// test {
///   let eithers : Array[@either.Either[Int32, String]] = [
///     Left(1),
///     Right("a"),
///     Left(2),
///     Right("b"),
///     Left(3),
///   ]
///   let (lefts, rights) = @either.partition(eithers)
///   assert_eq(lefts, [1, 2, 3])
///   assert_eq(rights, ["a", "b"])
/// }
/// ```
pub fn[L, R] partition(eithers : Array[Either[L, R]]) -> (Array[L], Array[R]) {
  let larr : Array[L] = Array()
  let rarr : Array[R] = Array()
  eithers.each(e => {
    match e {
      Left(l) => larr.push(l)
      Right(r) => rarr.push(r)
    }
  })
  (larr, rarr)
}

///|
/// Collects all Left values from an array of Either values into a new array.
/// Right values are ignored.
///
/// ```mbt check
/// test {
///   let eithers : Array[@either.Either[Int32, String]] = [
///     Left(1),
///     Right("a"),
///     Left(2),
///     Right("b"),
///     Left(3),
///   ]
///   let lefts = @either.collect_lefts(eithers)
///   assert_eq(lefts, [1, 2, 3])
///
///   let all_rights : Array[@either.Either[Int32, String]] = [
///     Right("a"),
///     Right("b"),
///   ]
///   let no_lefts = @either.collect_lefts(all_rights)
///   assert_eq(no_lefts, [])
/// }
/// ```
#alias(lefts_collect)
pub fn[L, R] collect_lefts(eithers : Array[Either[L, R]]) -> Array[L] {
  let larr : Array[L] = Array()
  eithers.each(e => {
    match e {
      Left(l) => larr.push(l)
      Right(_) => ()
    }
  })
  larr
}

///|
/// Collects all Right values from an array of Either values into a new array.
/// Left values are ignored.
///
/// ```mbt check
/// test {
///   let eithers : Array[@either.Either[Int32, String]] = [
///     Left(1),
///     Right("a"),
///     Left(2),
///     Right("b"),
///     Left(3),
///   ]
///   let rights = @either.collect_rights(eithers)
///   assert_eq(rights, ["a", "b"])
///
///   let all_lefts : Array[@either.Either[Int32, String]] = [Left(1), Left(2)]
///   let no_rights = @either.collect_rights(all_lefts)
///   assert_eq(no_rights, [])
/// }
/// ```
#alias(rights_collect)
pub fn[L, R] collect_rights(eithers : Array[Either[L, R]]) -> Array[R] {
  let rarr : Array[R] = Array()
  eithers.each(e => {
    match e {
      Left(_) => ()
      Right(r) => rarr.push(r)
    }
  })
  rarr
}

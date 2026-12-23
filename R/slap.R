#' Slap Operator
#'
#' @param expr An expression to evaluate carefully
#' @param message A message meant to be formatted by [cli::cli_bullets()] or a
#'   function.
#'
#' @return If `expr` succeeds, its result is returned.
#'
#' When `expr` generates an error, the `%!%` and `%!!%` operators
#' catch it and embed it in a new error thrown by [cli::cli_abort()].
#'
#' If `message` evaluates to a character vector, it is used as the
#' `message` argument of [cli::cli_abort()].
#'
#' If `message` evaluates to a function, the function is called with one
#' argument: the caught error from evaluating `expr`.
#'
#' When the current environment has an `error_call` object, it is
#' used as the `call` argument of [cli::cli_abort()].
#'
#' @section Operator precedence:
#' Like all `%op%` operators, `%!%` and `%!!%` bind tighter than arithmetic,
#' comparison and logical operators: `a() / b() %!% "ouch"` only handles errors
#' from `b()`. Use parentheses to cover the whole expression:
#' `(a() / b()) %!% "ouch"`. Pipelines don't need them:
#' `x |> a() |> b() %!% "ouch"` handles errors from the whole pipeline.
#'
#' @seealso [rlang::try_fetch()] to handle specific classes of conditions, or
#'   to recover from an error instead of rethrowing it.
#'
#' @examples
#' # g() throws an error
#' g <- function() {
#'   stop("ouch")
#' }
#'
#' # h() catches that error and embed it in a new error
#' # with "bam" as its message, the g() error as the parent error,
#' # and the caller environment as call=
#' h <- function(error_call = rlang::caller_env()) {
#'   g() %!% "bam"
#' }
#'
#' # f() will be used as the error call
#' f <- function() {
#'   h()
#' }
#'
#' # Error in `f()`:
#' # ! bam
#' # Caused by error in `g()`:
#' # ! ouch
#' tryCatch(f(), error = function(err) {
#'   print(err, backtrace = FALSE)
#' })
#'
#' @name slap
#' @export
`%!%` <- function(expr, message) {
  slap(expr, message, env = caller_env(), keep_parent = TRUE)
}

#' @name slap
#' @export
`%!!%` <- function(expr, message) {
  slap(expr, message, env = caller_env(), keep_parent = FALSE)
}

slap <- function(expr, message, env = caller_env(), keep_parent = TRUE) {
  force(env)

  # `expr` and `message` stay lazy: they are evaluated where the user wrote
  # them, so nothing in here can mask the user's variables
  withCallingHandlers(
    expr,
    error = function(err) {
      if (is.function(message)) {
        message <- message(err)
      }

      cli::cli_abort(
        message,
        parent = if (keep_parent) err,
        call = env$.__error_call__. %||% env$error_call,
        .envir = env(env, err = err)
      )
    }
  )
}

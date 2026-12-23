test_that("%!% works", {
  f <- function() {
    cli::cli_abort("ouch")
  }
  g <- function(error_call = current_env()) {
    f() %!% "bam {.code boom()}"
  }
  h <- function() {
    local_error_call(quote(foo()))
    f() %!% "bam {.code boom()}"
  }
  expect_snapshot(error = TRUE, stop("ouch") %!% "bam")
  expect_snapshot(error = TRUE, g())
  expect_snapshot(error = TRUE, h())

})

test_that("operators don't mask the user's variables", {
  env <- "env"
  keep_parent <- "keep_parent"
  expr <- "expr"
  message <- "message"

  expect_identical(env %!% "bam", "env")
  expect_identical(keep_parent %!!% "bam", "keep_parent")
  expect_identical(expr %!% "bam", "expr")
  expect_identical(message %!% "bam", "message")

  err <- expect_error(stop("ouch") %!% "{env} {keep_parent} {expr} {message}")
  expect_identical(err$message, "env keep_parent expr message", ignore_attr = TRUE)
  err <- expect_error(stop("ouch") %!% paste(env, keep_parent))
  expect_identical(err$message, "env keep_parent", ignore_attr = TRUE)
})

test_that("return() works on the left hand side", {
  f <- function() {
    return("early") %!% "bam"
    "late"
  }
  g <- function() {
    { return("early") } %!% "bam"
    "late"
  }
  expect_identical(f(), "early")
  expect_identical(g(), "early")
})

test_that("message can use the error, and be a function", {
  x <- 3
  err <- expect_error(stop("ouch") %!% "x = {x}: {conditionMessage(err)}")
  expect_identical(err$message, "x = 3: ouch", ignore_attr = TRUE)

  err <- expect_error(stop("ouch") %!% function(e) toupper(conditionMessage(e)))
  expect_identical(err$message, "OUCH", ignore_attr = TRUE)
})

test_that("%!!% drops the parent error", {
  expect_s3_class(expect_error(stop("ouch") %!% "bam")$parent, "simpleError")
  expect_null(expect_error(stop("ouch") %!!% "bam")$parent)
})

test_that("a pipeline is covered as a whole, arithmetic is not", {
  expect_error(1 |> stop() |> identity() %!% "bam", "bam")
  expect_error(stop("left") / 2 %!% "bam", "left")
  expect_error((stop("left") / 2) %!% "bam", "bam")
})

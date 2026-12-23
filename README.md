
<!-- README.md is generated from README.Rmd. Please edit that file -->

# slap <a href="https://slap.tada.science"><img src="man/figures/logo.png" align="right" height="138" /></a>

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![CRAN
status](https://www.r-pkg.org/badges/version/slap)](https://CRAN.R-project.org/package=slap)
[![R-CMD-check](https://github.com/tadascience/slap/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tadascience/slap/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

slap is a small experiment: a nicer way to write `withCallingHandlers()`
when all you want is to catch an error and rethrow a better one.

``` r
withCallingHandlers(
  solve(x),
  error = function(err) {
    cli::cli_abort("Can't invert {.arg x}.", parent = err)
  }
)
```

becomes

``` r
solve(x) %!% "Can't invert {.arg x}."
```

## Installation

``` r
pak::pak("slap")

# development version
pak::pak("tadascience/slap")
```

## Usage

`%!%` evaluates its left hand side. If that works, you get the result.
If it fails, the right hand side is the message of a new error, and the
original error is kept as its parent.

``` r
library(slap)

invert <- function(x, error_call = rlang::current_env()) {
  solve(x) %!% "Can't invert {.arg x}."
}

invert(diag(2))
#>      [,1] [,2]
#> [1,]    1    0
#> [2,]    0    1
invert(matrix(0, 2, 2))
#> Error in `invert()`:
#> ! Can't invert `x`.
#> Caused by error in `solve.default()`:
#> ! Lapack routine dgesv: system is exactly singular: U[1,1] = 0
```

When there is an `error_call` in the calling function, as above, the new
error is reported as coming from there.

`%!!%` slaps harder: the original error is dropped.

``` r
solve(matrix(0, 2, 2)) %!!% "This matrix can't be inverted."
#> Error:
#> ! This matrix can't be inverted.
```

### Messages

Messages are formatted by `cli::cli_abort()`, so they can have bullets,
inline markup, and use local variables. The original error is available
as `err`.

``` r
x <- matrix(0, 2, 2)
solve(x) %!!% c(
  "Can't invert a {nrow(x)}x{ncol(x)} matrix.",
  i = "{.fn solve} said: {conditionMessage(err)}"
)
#> Error:
#> ! Can't invert a 2x2 matrix.
#> ℹ `solve()` said: Lapack routine dgesv: system is exactly singular: U[1,1] = 0
```

The right hand side can also be a function of the original error, that
returns the message.

``` r
solve(x) %!!% function(err) toupper(conditionMessage(err))
#> Error:
#> ! LAPACK ROUTINE DGESV: SYSTEM IS EXACTLY SINGULAR: U[1,1] = 0
```

## Good to know

Like all `%op%` operators, `%!%` binds tighter than arithmetic,
comparison and logical operators. Use parentheses to cover the whole
expression. Pipelines don’t need them.

``` r
a() / b() %!% "ouch"         # only handles errors from b()
(a() / b()) %!% "ouch"       # handles errors from a(), b() and the division
x |> a() |> b() %!% "ouch"   # handles errors from the whole pipeline
```

slap rethrows every error, and that is all it does. To handle specific
classes of conditions, or to recover from an error, use
[`rlang::try_fetch()`](https://rlang.r-lib.org/reference/try_fetch.html).

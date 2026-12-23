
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

## Installation

``` r
pak::pak("tadascience/slap")
```

## Example

``` r
library(dplyr)
library(slap)

# suppose you have a function that throws an error
boom <- function() stop("An error occured in boom()")
# and you want to use it in e.g. dplyr::summarise()
# summarise(mtcars, mpg = boom())

# if you want to catch it and rethrow an error that is more
# meaningful to you, one way is to use withCallingHandlers()
withCallingHandlers(
  summarise(mtcars, mpg = boom()), 
  error = function(err) {
    cli::cli_abort("ouch", parent = err)
  }
)

# but that's kind of boring, so instead you can use the 
# slap operator %!% to slap away the eror
summarise(mtcars, mpg = boom()) %!% "ouch"

# or the double slap operator %!!% if you don't want to keep the parent error
summarise(mtcars, mpg = boom()) %!!% "ouch" 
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

slap rethrows every error. To handle specific classes of conditions, or
to recover from an error, use
[`rlang::try_fetch()`](https://rlang.r-lib.org/reference/try_fetch.html).

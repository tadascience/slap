# Changelog

## slap 2026.12.0

- Added a `NEWS.md` file to track changes to the package.

- `%!%` and `%!!%` no longer mask variables called `env` or
  `keep_parent` in the expression or the message.

- [`return()`](https://rdrr.io/r/base/function.html) now works on the
  left hand side of `%!%` and `%!!%`.

- `expr` and `message` are now evaluated as ordinary lazy arguments. The
  operators no longer process `!!` themselves; functions that support
  it, such as dplyr verbs, still do. When
  [`stop()`](https://rdrr.io/r/base/stop.html) is called directly on the
  left hand side, the parent error is reported as coming from
  [`withCallingHandlers()`](https://rdrr.io/r/base/conditions.html).

- Documented operator precedence.

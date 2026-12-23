# slap (development version)

* Added a `NEWS.md` file to track changes to the package.

* `%!%` and `%!!%` no longer mask variables called `env` or `keep_parent` in the
  expression or the message.

* `return()` now works on the left hand side of `%!%` and `%!!%`.

* `expr` and `message` are now evaluated as ordinary lazy arguments. The
  operators no longer process `!!` themselves; functions that support it, such as
  dplyr verbs, still do. When `stop()` is called directly on the left hand side, the
  parent error is reported as coming from `withCallingHandlers()`.

* Documented operator precedence.

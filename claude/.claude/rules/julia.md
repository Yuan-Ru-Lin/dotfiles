---
paths:
  - "**/*.jl"
  - "**/Project.toml"
---

- Always run Julia with `--project=.`.
- Tests live in `test/`, with `test/runtests.jl` as the entry point. Run them only with `julia --project=. -e 'using Pkg; Pkg.test()'`.
- Log with `@debug`, `@info`, `@warn`, `@error`, `@show`. Do not use `println` or `print`.
- Prefer built-in libraries, and concise functional expressions over imperative control flow.

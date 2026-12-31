# Changelog

## [0.6.1](https://github.com/seuros/padded_cell/compare/v0.6.0...v0.6.1) (2026-12-31)


### Bug Fixes

* **deps:** require magnus 0.10 ([00b05b4](https://github.com/seuros/padded_cell/commit/00b05b41be76aa018b4f6141ce18e0a7a2c29b5d))

## [0.6.0](https://github.com/seuros/padded_cell/compare/v0.5.1...v0.6.0) (2026-12-28)


### Features

* support Ruby 4.1 and ship dual-ABI Linux and macOS gems ([#7](https://github.com/seuros/padded_cell/issues/7)) ([0d32113](https://github.com/seuros/padded_cell/commit/0d321135286568fc5613901786190885020b797c))

## [0.5.1](https://github.com/seuros/padded_cell/compare/v0.5.0...v0.5.1) (2026-11-27)


### Bug Fixes

* resolve spec classes named by their description ([7c065c1](https://github.com/seuros/padded_cell/commit/7c065c121c6059f3b740e658c25136abeac4ff84))

## [0.5.0](https://github.com/seuros/padded_cell/compare/v0.4.0...v0.5.0) (2026-11-27)


### Features

* honor Minitest 6.1's abstract_test_case! ([387ae4f](https://github.com/seuros/padded_cell/commit/387ae4f63d5816caed779fc6dcf667942683c4af))
* refuse to run after minitest/autorun installed its at_exit ([bd3e81d](https://github.com/seuros/padded_cell/commit/bd3e81d40940fe791f086601e69d1c0f4a7c57e9))

## 0.4.0 (2026-11-08)

- `PADDED_CELL_ASYLUM`: retries failures from the environment. N retries,
  or `true`/`yes`/`on` for the default 2; `0`, `false`, `no` and `off` leave
  it off. `--asylum` still wins.
- `--coverage-map PATH` (or `PADDED_CELL_COVERAGE_MAP`): the lines each test
  ran, as JSON lines (`{"id":…,"file":…,"line":…,"covers":{path => lines}}`),
  for CI that reruns only the tests a diff touches. Turns on
  `--coverage=lines,methods` when coverage is off; never changes the summed
  report. Free with `--isolation test`; with `--isolation worker`, two
  coverage copies per test.

## 0.3.0 (2026-11-08)

- `--budget SECONDS`: a deadline for the whole run, loading included. Once
  it's spent, nothing more is dispatched and running tests are killed. Tests
  it left out fail the run (exit 1). `--timeout` never outlives it.
- Workers that keep dying (more than 4 per worker, at least 16, in 10s) are
  no longer replaced forever. padded_cell gives up, reports how many tests
  never ran, and exits 1. Uses `supervisor-machines`.
- A replacement worker that died before its first test crashed the run with
  `Errno::EPIPE` (exit 2). A worker reset mid-frame is now reported as dead.
- `--asylum` retry seeds keep all 64 bits: they were folded modulo 0xffff,
  so large `--seed`s shared the same few retry seeds.

## 0.2.0 (2026-10-11)

- Built-in coverage: `--coverage[=lines,branches,methods,eval]` (or
  `PADDED_CELL_COVERAGE`) measures the runner, every worker and every cell,
  and sums them exactly. Configured with `PaddedCell.coverage` in the test
  helper: tracked files, filters, groups, the `:rails` profile. Honors
  `# :nocov:` blocks and `# simplecov:disable` comments. Writes
  `coverage.md` (the code that never ran, for agents, reviews and CI
  summaries), `lcov.info`, and `coverage.json` / `.resultset.json`.
  `minimum`, `minimum_by_file`, `minimum_by_group` and `maximum_drop` fail a
  whole passing run with exit 3. `--coverage-merge` merges shards' reports.
- `--seed` must be 0 to 2**64 - 1; others crashed the planner.
- `--asylum[=N]`: retry failed tests (N times, default 2) after the run,
  alone and in fresh cells. Tests that pass on retry count as passed and are
  reported as flaky, with the likely cause (timing and shared state, or
  randomness and order) and their first failure; JUnit gets
  `<flakyFailure>`, JSON a `flaky` field.
- A `cleanup` hook that raises fails the run (exit 1), `--asylum` retries
  included. It exited 0 when the tests passed.
- A passing run filtered with `--name` exits 0: it exited 1, reporting that
  nothing ran.
- `--list` applies `--name` and `--exclude`, before `--shard`, as a run does.
- An invalid `--name` or `--exclude` regexp is a usage error (exit 2), not a
  crash.

## 0.1.0 (2026-10-11)

First release, for CRuby 4.0+ and Minitest 6 on Linux, macOS and FreeBSD: a
drop-in runner for Minitest and Rails test suites. Windows, JRuby and
TruffleRuby are not supported.

- Fork-per-test cells (`--isolation test`) or long-lived workers
  (`--isolation worker`); crashes, `exit`, `exit!` and `--timeout` become
  error results, and dead workers are replaced.
- Static discovery with Prism: `file:line[-line]`, `--list` and `--shard I/N`
  without loading tests.
- Tests grouped by class (fixtures load once per class), seeded order,
  slowest classes and tests first from the previous run's timings; idle
  workers split big classes. `--shard` splits by class.
- Worker isolation by default when Active Record fixtures are loaded.
- Minitest's reporters and plugins, plus `--junit` and `--json` reports.
- `PaddedCell.before_fork` / `after_fork` / `cleanup` hooks; ActiveSupport's
  parallelization hooks and Active Record's per-worker test databases.
- Discovery and scheduling in Rust, as a native extension: precompiled gems
  for Linux, macOS and FreeBSD, a source gem that compiles it elsewhere.

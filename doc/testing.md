# Testing

`just ci` checks formatting, lint, the Erlang build, tests, examples and README
code blocks. Run `gleam build --target javascript --warnings-as-errors` and
`gleam test --target javascript` for the second target. CI also exercises Gleam
1.15.0 on OTP 26, 27 and 28, the latest Gleam 1.x on OTP 29, and Node 18 and LTS.

## Vectors and regression tests

Codec tests use fixed outputs from RFC 4648, RFC 9285, BIP 173, BIP 350, Z85 and
NIST SHA-256 vectors. They cover empty inputs, leading zero bytes, padding,
checksums, malformed characters and metadata. Byte codecs retain large-payload
tests, while integer tests check canonical spelling and each target's limits.

The `regression_*_test.gleam` files test original-input diagnostics, validation
order, metadata mismatches, whole-byte admission and registry coverage. Short
literal inputs fix each expected grapheme and index, including combined Unicode
characters, CRLF, trimmed whitespace and multibase prefixes. The alignment
matrix covers every encoding selection and all supported multibase paths.

`test/facade_test.gleam` lists every `Encoding` variant and checks that each
round-trips through `encode` and `decode`, that each multibase encoding
round-trips through its prefix, and that common decode errors name the
character, position or length.

## Public API

`test/public_api.txt` lists every public type, constructor, constant and
function signature, written by `scripts/public_api.py` from
`gleam export package-interface`. CI and `just public-api-check` fail
when the API no longer matches the file, so a removed function, a changed
signature or a new constructor shows up in review. After an intended change,
run `just public-api-update` and commit the file.

## Deprecated modules

`core_compat_test.gleam` checks `yabase/core/encoding` and `yabase/core/error`
against outputs written by yabase 0.25.0. It binds the functions as externals
because CI builds with warnings as errors and a direct call to a deprecated
function is a warning.

## Independent oracles

`regression_wire_fixture_test.gleam` compares hexadecimal and the four ASCII
Base64 encoders against literal outputs computed with Python's standard library.
The corpus contains every possible single byte and additional empty, padded,
leading-zero and multibyte inputs. These fixtures remain independent after the
encoders delegate to `gleam_stdlib`.

`differential_test.gleam` retains comparisons with `gleam_stdlib` for encoding
compatibility and decoding. For delegated encoders, those comparisons alone are
not an independent implementation oracle. On Erlang, SHA-256 is also compared
with `crypto:hash(sha256, _)` across block-padding boundaries. Base58Check and
Bech32 regression tests use fixed checksum vectors computed independently of
the package's encoder.

## Generated properties

`yabase_metamon_test.gleam` exercises byte round trips through `Encoding` and
multibase. A round trip complements fixed vectors: two functions can agree on
the same incorrect representation, so it does not replace an independent
expected output.

`.github/workflows/nightly-property.yml` repeats the suite with
`METAMON_RUNS_MULTIPLIER=10` and fresh seeds. Keep a failing input as a regression
case and use the reported seed to reproduce a property failure.

## README checks

`readme_drift_test.gleam` verifies one generated table with all 23 accepted
multibase prefixes. `just gen-readme` prints the table from the public registry.
`scripts/verify-readme.sh` checks fenced Gleam examples in a temporary consumer
and rejects empty discovery and incomplete fences. Example programs remain
under `examples/`; `just verify-examples` compiles them and runs each `main` on both targets.

## Coverage

`gleam run -m metamon/mutation -- coverage` (`just coverage`, after `gleam build --target erlang`) runs the tests on the Erlang target with every module under `src/` measured and writes `build/coverage/lcov.info`; `.github/workflows/coverage.yml` reports it with octocov on pull requests and main. On 2026-11-28 it reached 98.0% of lines (1064 of 1086).

## Mutation testing

`gleam run -m metamon/mutation` changes one operator, `!` or boolean literal in a module under `src/` at a time and runs `gleam test --target erlang` on each change. `.github/workflows/mutation.yml` mutates the modules a pull request or push changes and fails on a survivor that `doc/mutation/baseline.json` does not list; the weekly run mutates every module. `just mutation` runs it locally and `just mutation-record` records the baseline. The score is (killed + timed out) / (killed + timed out + lived). Some mutants loop forever and allocate without end; since metamon 0.18.0 a test process that grows past 1 GiB is killed and the mutant counts as killed.

The first run (2026-11-27) scored 88.2% with 42 survivors, three of them looping mutants whose test runs an out-of-memory killer stopped, which counted as passing. Tests were then added for error positions after whitespace, CR LF and padding in Base45, Base91 and Base64Dq, the length reported for a lone final Ascii85 character after `z`, `y` or CR LF, the largest two- and three-symbol Base45 groups, Base91 vectors at the queue boundaries computed with the reference algorithm, a lone Base32 data character before padding, Base58Check version 255, the first and last HRP characters of Bech32 and the index of an invalid one, and the bit size of large unaligned input, and the score rose to 94.7%. On 2026-12-23 seven more survivors went away with the code they were in. Five changed a character position that the invalid-character error ignored, and two changed a value the integer decoder computed twice. The 12 survivors left change nothing on Erlang:

- Four are in checks that only matter on JavaScript. The integer range check does nothing on Erlang (1). A remainder in SHA-256 is never negative on Erlang, and its sums never land on an exact multiple of 2^32 in the tests (2). The high word of the SHA-256 length is 0 for any input below 512 MiB, either way (1).
- ASCII fast paths (4): a non-ASCII character never starts with byte 128, and the fast path and the general path count the same length.
- The number of digits per limb in the big-number codecs (3): any limb size gives the same digits on Erlang, whose integers do not overflow.
- Emitting a bit group as soon as it is full or one byte later (1), which gives the same symbols.

<!-- mutation:start -->
| Module | Killed | Lived | Timed out | Score |
|---|---:|---:|---:|---:|
| `yabase` | 308 | 9 | 0 | 97.2% |
| `yabase/core/encoding` | 2 | 0 | 0 | 100.0% |
| `yabase/internal/sha256` | 13 | 3 | 0 | 81.3% |
| all | 323 | 12 | 0 | 96.4% |
<!-- mutation:end -->

## Historical mutation testing

The following results describe the pre-refactor source on 2026-11-19. They are
not coverage measurements of the current API. A local `gleam_mutate.py` script
changed operators and Boolean results and ran the Erlang tests; timed-out
mutants counted as killed. The score was killed / (killed + lived).

| Run | Killed | Lived | Score |
|-----|-------:|------:|------:|
| Initial suite | 308 | 135 | 69.5% |
| After error-position assertions | 360 | 79 | 82.0% |

That exercise exposed incorrect Ascii85 error positions after whitespace,
fixed in #119. Keep position assertions when reorganizing codec internals;
changing a reported index must affect a test that observes the public error.

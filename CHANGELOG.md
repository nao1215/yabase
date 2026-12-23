# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.28.0] - 2026-12-23

### Added

- `yabase/core/encoding` and `yabase/core/error` are back as deprecated wrappers around the `yabase` module, with the public API they had in 0.25.0. Packages that allow yabase below 1.0.0 could not compile against 0.26.0 and 0.27.0 without them. Results follow the corrections made since 0.25.0, so an encoder that panicked on a partial byte returns `InvalidLength(bit_size)`.

### Fixed

- On JavaScript, `decode_int` and `decode_int_base58check` return `Error(NonCanonical)` for thousands of leading zero digits instead of throwing `RangeError: Maximum call stack size exceeded`. Erlang already returned the error.

## [0.27.0] - 2026-11-23

### Changed

- `UnsupportedForInt` carries the same name as `encoding_to_string`, for example `"base64dq"` and `"base64pad"`, instead of the removed constructor spellings `"Base64(DQ)"` and `"Base64(Standard)"`.
- Decoding with an uppercase expected Bech32 HRP returns `InvalidHrp("HRP must be lowercase")`, as encoding with the same `Encoding` does, instead of an `UnexpectedHrp` that can never match.

### Fixed

- On Erlang, a decoder given a String that is not UTF-8 (possible through FFI) returns `InvalidCharacter("", position)` for the first invalid byte. Alphabet-table decoders such as Base64 and Base58 crashed on such input, and Adobe Ascii85 silently dropped everything after the invalid byte and could return `Ok`.

## [0.26.0] - 2026-11-23

### Changed

- Breaking: consolidate the public API in `yabase`. `encode(data, using:)`, `decode(value, using:)`, `encode_multibase(data, using:)` and `decode_multibase(value)` replace the old root argument order, `core/encoding.encode` / `decode_as`, `core/multibase.encode_with_prefix` / `decode` / `decode_bytes`, codec-level `encode` / `decode`, and all `facade.encode_*` / `decode_*` shortcuts. Every encoder returns `Result(String, CodecError)` and rejects partial bytes with `UnalignedInput(bit_size)`.
- Replace the selection helpers in `core/encoding` with public `Encoding` constructors. Remove `Base32Variant`, `Base58Variant`, `Base64Variant` and `Base85Variant`; their choices are direct encoding variants. `Base16Lowercase` retains `base16.encode_lowercase` and `facade.encode_base16_lowercase`. `Base32CrockfordCheck` retains `encode_check` / `decode_check`, and `Bech32Encoding(hrp, Bech32m)` retains `bech32.encode_default`.
- Move `CodecError`, `Encoding`, `Decoded`, `Base58CheckDecoded`, `Bech32Decoded`, `Bech32Variant`, `int53_max` and `int64_max` to the root. Remove the `CodecError` aliases, `decoded_data` / `decoded_encoding` getters, and opacity from the decoded records. Their fields are public. `decode_base58check` and `decode_bech32` preserve automatic metadata decoding; `decode_base16_strict`, `decode_base32_strict` and `decode_base64_strict` preserve the three strict decoders.
- Replace `intid.encode_int_*`, `decode_int_*`, `decode_int_*_bounded` and `decode_int_bounded` with `encode_int(value, using:)` and `decode_int(value, using:, up_to:)`. Keep `encode_int_base16_compact` for its distinct spelling and `decode_int_base58check(value, up_to:)` for version-independent decoding. All ten integer formats remain supported, with inclusive optional bounds, canonical representations and existing target limits.
- Rename `multibase_name` to `encoding_to_string` and `from_multibase_prefix` to `encoding_from_multibase_prefix`; keep `multibase_prefix` at the root. Preserve all 23 accepted prefixes. Remove `Target`, `target_erlang`, `target_javascript`, `supports_target` and `is_javascript_safe`; every byte codec supports both targets. `IntCodec`, `int_codec`, `normalise_for_multibase_prefix` and `core/guard.assert_byte_aligned` are no longer public. Multibase normalization and byte alignment are handled by the consuming operations.
- Distinguish invalid Base58Check versions and metadata mismatches with `InvalidVersion`, `UnexpectedVersion`, `UnexpectedHrp` and `UnexpectedBech32Variant`. Bech32 reports `MixedCase` and `NonZeroPadding`; Adobe reports `MissingDelimiter` with an original-input insertion boundary. Actual checksum failures remain `InvalidChecksum`.
- Delegate hexadecimal and the four ASCII Base64 encoders to `gleam_stdlib` after byte-alignment validation. Keep format-specific decoders for their diagnostics and accepted wire forms.

For example, the former Base64 facade call returned a string:

```gleam
// Before
import yabase/facade
let encoded = facade.encode_base64(<<"Hello":utf8>>)

// After
import yabase
let assert Ok(encoded) = yabase.encode(<<"Hello":utf8>>, using: yabase.Base64)
```

### Fixed

- Report the original invalid grapheme and its zero-based position through compact hexadecimal padding, Bech32 separators, Adobe outer whitespace, multibase prefixes and Crockford ignored hyphens. ASCII case folding no longer changes the character reported to callers.
- Reject a combining mark immediately after Adobe's opening delimiter instead of dropping it and sometimes accepting malformed input as empty bytes. Delimiters are sliced by their ASCII byte width. Preserve the existing empty `<~>` spelling and the canonical `<~~>` output, and use the same outer whitespace set on both targets and supported standard-library versions.
- Keep Base58Check wire/checksum validation before expected-version validation, and distinguish a valid payload with mismatched metadata from a bad checksum. Preserve error precedence before optional integer bounds.

### Documentation

- Rewrite public API docs and executable examples around the root API. Shorten README and update contribution and testing instructions. Strengthen README verification so zero discovered examples or an incomplete code fence fails, and preserve the complete generated multibase registry table.

## [0.25.0] - 2026-11-22

### Fixed

- Base8, Base10, Base36, Base58 (Bitcoin and Flickr), Base62, Crockford Base32 and Base58Check now preserve all bytes on JavaScript beyond the safe integer range and terminate for inputs larger than 128 bytes. Leading zero bytes and Crockford checksums are preserved on both targets.
- Base2 decoding no longer overflows the JavaScript stack on large inputs.
- Z85 and RFC 1924 Base85 decoders reject non-ASCII suffixes that could previously be ignored when the grapheme count was a multiple of five.
- Case-insensitive ASCII codecs, including Bech32 and Crockford check symbols, reject Unicode characters that case-fold into alphabet characters. Invalid-character errors preserve the full offending grapheme and its position.
- Adobe Ascii85 now accepts CRLF whitespace consistently with the other supported ASCII whitespace, including inside groups.
- Corrected the RFC 1924 alphabet's 4-byte grouping description, the Flickr alphabet order, Crockford examples and check alphabet, Adobe's lack of the 'y' shortcut, integer Base16 documentation and the compilable integer-error example. The README now links only to strict decoders that exist.

### Changed

- Multibase prefix `7` now encodes and decodes 3-bit groups according to the multibase specification; `"yes mani !"` encodes as `7362625631006654133464440102`. The standalone `yabase/base8` numeric format is unchanged.
- Multibase prefixes `c` and `t` now emit lowercase Base32 and Base32 Hex payloads.
- Z85, RFC 1924 Base85, Base58Check and Bech32 encoders return `InvalidLength(bit_size)` for input that is not a whole number of bytes, instead of silently dropping bits. Whole-byte Z85 and RFC 1924 length errors still report byte length.
- All `intid.decode_int_*` functions now reject extra leading zeros, alternate letter case and Crockford aliases with `NonCanonical`. Base16 still accepts the byte-aligned and compact encoder outputs, and Base58Check accepts any version in the version-agnostic helper but requires a minimal non-empty payload. JavaScript integer encoders and decoders now return `Overflow` above `2^53 - 1`; Erlang integers remain arbitrary precision.
- `intid.int64_max` remains an `Int` constant and is `2^63 - 1` on Erlang; on JavaScript it is capped at `2^53 - 1`, the largest exactly representable integer. JavaScript builds now pass and enforce `--warnings-as-errors` in CI.
- `is_javascript_safe` and `supports_target` now return `True` for every encoding on both targets after replacing whole-number radix conversion with bounded limbs.
- Base2, Base16, the Base32 and Base64 bit-group codecs, the Base85 family, Base45, Base91 and Base64 DQ decode through linear loops that join output once. SHA-256 and Bech32 checksums use standard bitwise operations, reducing checksum overhead.
- README generation helpers now live in `dev/` and are excluded from the published library sources. `just gen-readme` continues to print the table, and `dev/benchmark.sh` measures 10 KB and 100 KB decoding on both targets.

## [0.24.0] - 2026-11-19

### Changed

- GitHub Releases now attach the Hex package tarball, `checksums.txt`, a keyless cosign signature bundle for it and build provenance (`*.intoto.jsonl`). See "Verifying releases" in the README.

### Fixed

- `ascii85.decode` and `adobe_ascii85.decode` report the right position in `InvalidCharacter` and `InvalidLength` after whitespace inside a group. Each space, tab or newline inside a group used to shift every later position one character too early (`"87cU RD]v"` reported the invalid `v` at 7 instead of 8).

## [0.23.0] - 2026-09-10

### Changed

- `gleam.toml` now declares `gleam = ">= 1.15.0"`, the oldest compiler that builds and tests the package unchanged (the `[dev_dependencies]` key needs 1.15). CI tests that floor on OTP 26, 27 and 28, and the latest Gleam 1.x on OTP 29.
- `yabase/dev/gen_readme`, the script that prints the README tables, is now an internal module and no longer appears in the HexDocs API reference.

## [0.22.0] - 2026-05-21

### Added

- `intid.encode_int_base16_compact/1`: leading-zero-dropping companion to the existing byte-aligned `intid.encode_int_base16/1`, so the `encode_int_*` family now has a uniform compact variant across base10/base16/base36/base58/base62 (`encode_int_base16_compact(1) == Ok("1")`, `encode_int_base16_compact(2025) == Ok("7E9")`); the byte-aligned `encode_int_base16/1` is unchanged. `intid.decode_int_base16/1` now also accepts odd-length input (internally zero-padded on the left), so `decode_int_base16(encode_int_base16_compact(n) |> result.unwrap_or("")) == Ok(n)` round-trips for every non-negative `Int`; the low-level `base16.decode/1` keeps its strict even-length contract. (#99)

### Changed

- **BREAKING**: every `intid.encode_int_*` function now returns `Result(String, CodecError)` instead of `String`, and rejects negative inputs with the new `Error(NegativeValue(value))` variant on `CodecError`. The previous behaviour silently absolutized negatives via `int.absolute_value`, which broke the `decode(encode(n)) == n` round-trip whenever `n < 0` and let two distinct inputs (`-1` and `1`) collide on the same encoded string. Callers that fed only non-negative values into `encode_int_*` need to unwrap the new `Result` (either `let assert Ok(s) = ...` for known-safe call sites, or `result.map` / `case` for ones that already accept negatives at the boundary). The new `NegativeValue(value: Int)` variant on `CodecError` is exported via the existing `yabase/core/error` and the `intid.CodecError` re-export. Closed #84; regressed in #100. (#100)
- **BREAKING**: `intid.decode_int_base58` (and `decode_int_base58_bounded`) now enforces canonical wire form. Inputs that decode to a value `n` but are not byte-equal to `encode_int_base58(n)` — the previously-tolerated leading-`"1"` aliases such as `"15Q"`, `"115Q"`, `"1115Q"` — return `Error(NonCanonical)` instead of `Ok(255)`. `"1"` alone remains the canonical encoding of `0` and decodes to `Ok(0)`; only **extra** leading `"1"` characters are rejected. This closes the silent-duplicate-ID surface for ID callers (URL shorteners, idempotency keys, database lookups, cache keys) where two distinct wire strings used to name the same row, breaking deduplication and cache invariants. The other `decode_int_*` codecs (base10 / base16 / base32 RFC 4648 / Crockford / Crockford-Check / base36 / base58 Flickr / base62) still accept leading zero characters leniently; applying the same canonical-form check to them consistently is tracked as a follow-up. The `NonCanonical` variant on `CodecError` is the existing one already used by `base16.decode_strict` / `base32/rfc4648.decode_strict` / `base64/standard.decode_strict`, so callers that already pattern-match `Error(NonCanonical)` for those strict decoders inherit the same shape here without a new variant to handle. Closes #101. (#101)

## [0.21.0] - 2026-05-18

### Documentation

- README's `decode_base64_strict("TR==")` example now annotates the result as `Error(NonCanonical)` instead of `Error(InvalidPadding)`. The `CodecError` type has no `InvalidPadding` constructor, so pattern-matching the README's snippet failed to compile. The strict decoders' own doc-strings already used the correct variant name; this fix aligns the README with both the type and the docstrings. (#96)

## [0.20.0] - 2026-05-12

### Added

- `intid.encode_int(encoding:, value:)`,
  `intid.decode_int(encoding:, value:)`, and
  `intid.decode_int_bounded(encoding:, value:, max:)`: the generic
  integer-side facade that mirrors `yabase.encode` / `yabase.decode`
  for runtime codec selection. Picks the right per-base helper from
  an `Encoding` value so callers writing their own dispatch
  (`case enc { Base58 -> intid.encode_int_base58(n); ... }`) can
  delete the boilerplate. Supports the same integer-domain codecs
  the per-base helpers already cover (Base10, Base16, Base32
  RFC4648 / Crockford / CrockfordCheck, Base36, Base58 Bitcoin /
  Flickr, Base58Check, Base62). Surfaces a new `UnsupportedForInt`
  error variant on `CodecError` for byte-only encodings (Base2,
  Base8, Base64 family, Base85 family, Base91, Bech32, the
  remaining Base32 variants). The per-base `encode_int_*` /
  `decode_int_*` / `decode_int_*_bounded` helpers stay for callers
  who pick the codec at compile time — no breaking change. (#93)

## [0.19.0] - 2026-05-11

### Added

- **`yabase/intid.encode_int_base16` / `decode_int_base16` /
  `decode_int_base16_bounded`**: closes the API symmetry gap where
  every other base in `intid` (base10, base32 RFC 4648 / Crockford,
  base36, base58 Bitcoin / Flickr / check, base62) had `encode_int_*`
  and `decode_int_*` helpers but base16 was missing. The new helpers
  route through `yabase/base16` and use the canonical RFC 4648 §8
  uppercase output. Lenient case-insensitive read on the decode side,
  matching the rest of the family. Adds 9 regression tests covering
  zero, single byte, canonical uppercase, empty input rejection,
  round-trip, case-insensitive read, invalid character, and the
  bounded variants. Closes #85.
- **`yabase/base16.decode_strict/1`**: canonical-form check for hex
  digests, mirroring the existing `decode_strict` on `base32/rfc4648`
  and `base64/standard`. Returns `Error(NonCanonical)` for input
  that decodes successfully but is not byte-equal to `encode/1`'s
  output — i.e. lowercase (`encode_lowercase/1`'s output), mixed
  case, or any other deviation from the RFC 4648 §8 canonical
  uppercase form. Useful for HMAC/TOTP/WebAuthn/content-addressable
  storage workflows where the encoded string itself is part of the
  contract. Other failure modes (`InvalidCharacter`,
  `InvalidLength`) surface unchanged from `decode/1`. Closes #87.

### Documentation

- **`yabase/intid` negative-input handling**: every `encode_int_*`
  function silently normalizes negative inputs to
  `int.absolute_value`. The previous module docstring mentioned this
  in passing — easy to miss because it was buried inside a long
  paragraph and the per-function one-liners said "non-negative
  `Int`" without noting what happens when callers pass a negative.
  Move the negative-input note to a dedicated `## Negative inputs
  are silently absolutized` subsection at the top of the module
  doc, calling it out as an intentional but footgun-prone design
  choice and showing the recommended boundary-check pattern. Update
  every `encode_int_*` function's one-line docstring to read
  "Negative inputs are normalized to `int.absolute_value`; see the
  module note ..." so callers can't miss it. Behaviour itself is
  unchanged — the contract is the same, just made more visible.
  Closes #84.

### Fixed

- **Security / Functional Suitability**: `base32/rfc4648.decode_strict`
  was upper-casing the input before comparing to the canonical
  re-encoding (`encode(bytes) == string.uppercase(input)`), which
  silently accepted lowercase and mixed-case input — exactly the
  axis the strict path exists to gate. The check is now byte-equal
  (`encode(bytes) == input`), so lowercase, mixed-case, missing
  padding, and any other deviation from `encode/1`'s output are
  rejected with `Error(NonCanonical)`. This closes the replay-attack
  surface where two distinct wire forms (e.g. `MZXW6===` and
  `mzxw6===`) both validated as canonical for the same bytes —
  important for HMAC / TOTP / WebAuthn / content-addressable-storage
  use cases that were the entire reason for the strict path.
  The docstring is updated to state the contract clearly. The
  pre-existing test that asserted the buggy behaviour
  (`rfc4648_decode_strict_lowercase_canonical_passes_test`) is
  rewritten to assert the new contract, and two new regression tests
  cover mixed case and missing-padding cases. Closes #86.



### Documentation

- README gains a `## Strictness` section between `## Quick start`
  and `## Integer IDs`. The new section names the lenient-by-
  default `decode_base32` / `decode_base64` posture, shows the
  `decode_base64("TR==")` repro for non-canonical pad bits (RFC
  4648 §3.5), points at the `_strict` siblings on the facade,
  cross-references the per-encoding strict variants for URL-safe
  / hex / nopadding, and gives the lenient-vs-strict default
  recommendation (strict for attacker-controlled input, lenient
  for friendly producers). Closes the discoverability gap from
  #79 — the strict variants shipped in #39 but the README never
  mentioned them. (#79)

### Added

- **`yabase/intid`**: `encode_int_base10` /
  `decode_int_base10` / `decode_int_base10_bounded` close the
  decimal gap in the integer-id surface. Every other base
  (base32 RFC 4648 / Crockford, base36, base58 Bitcoin /
  Flickr, base62) had encode/decode/bounded-decode helpers; the
  base10 omission broke switch-case bench harnesses (\"swap
  base58 for base62 to compare ID lengths, hit a compile error
  on `encode_int_base10`\") and forced callers to special-case
  decimal with `int.to_string` / `int.parse` plus a hand-rolled
  bounds check. The new helpers route through `yabase/base10`
  for symmetry with the rest of the family. (#78)
- Property-based round-trip tests using
  [metamon](https://github.com/nao1215/metamon) covering every
  encoding's `decode(encode(data)) == Ok(data)` invariant. Lives
  in `test/yabase_metamon_test.gleam` and pins the documented
  round-trip law for: base16 (upper / lowercase), base32 RFC 4648
  / hex / Crockford / Clockwork, base64 standard / urlsafe /
  nopadding, base10, base36, base45, base58 Bitcoin, base62,
  base91, ascii85 (4-byte-aligned inputs), z85 (4-byte-aligned
  inputs). The 4-byte-aligned generators stay inside ascii85 /
  z85's documented length contract; non-conforming length is
  rejected with `LengthNotMultipleOf4` per the existing strict
  variants and is exercised by the per-encoding test files.

## [0.17.0] - 2026-05-09

### Added
- **`yabase/intid` gains checksum-bearing `_check` variants** for the
  Crockford Base32 and Base58Check codecs, removing the
  `Int → BitArray → encode_check / decode_check → BitArray → Int`
  dance every caller previously reimplemented. New helpers:
  `encode_int_base32_crockford_check`,
  `decode_int_base32_crockford_check[_bounded]`,
  `encode_int_base58check`,
  `decode_int_base58check[_bounded]`. The decoders surface
  `Error(InvalidChecksum)` on a mistyped input — the whole reason
  callers reach for the checksummed variant. Base58Check is fixed at
  version byte `0` (Bitcoin mainnet P2PKH); callers who need a
  different version still drop to `yabase/base58check` directly. (#73)
- **`yabase/intid` and the top-level `yabase` module now re-export
  `CodecError`** as a public type alias, so callers who only
  `import yabase/intid` (or only `import yabase`) can type-annotate a
  wrapper around `decode_int_*` / `encode` / `decode` without reaching
  into `yabase/core/error`. The alias preserves type identity (it
  resolves to the same `CodecError` the underlying functions already
  return), so existing code keeps working unchanged. (#74)

## [0.16.0] - 2026-05-08

### Tests
- New `test/empty_input_round_trip_test.gleam` pins the empty-input
  round-trip contract uniformly across all 32 facade pairs in
  `yabase/facade`. For every total `encode_*` function, the test
  asserts `decode(encode(<<>>)) == Ok(<<>>)`. For the two `Result`-
  returning encoders (Z85, RFC 1924 Base85) the same round-trip is
  pinned via `let assert Ok(encoded) = encode(<<>>)`. The RFC 4648
  family additionally pins `decode("") == Ok(<<>>)` directly. A future
  refactor that flips the rule for one codec now surfaces here as a
  single-test diff. metamon is not a dev-dep so the property is
  exercised exhaustively over the facade rather than via
  `forall_round_trip`. (#70)

## [0.15.0] - 2026-05-07

### Added

- **Checksum-bearing encodings now fit the `Encoding` ADT.** New
  smart constructors `encoding.base58_check(version: Int)`,
  `encoding.bech32(hrp: String)`, and `encoding.bech32m(hrp: String)`
  return `Encoding` values that the unified `yabase.encode` and
  `yabase.decode` family dispatches alongside the plain codecs.
  `yabase.decode` rejects any wire whose embedded checksum-bearing
  metadata (Base58Check version, Bech32 HRP / variant) does not
  match what the caller declared on the `Encoding` value:
  - Base58Check version mismatch → `Error(InvalidChecksum)` (the
    version is part of the checksummed payload, so a mismatch is a
    checksum-class failure on the wire).
  - Bech32 HRP mismatch → `Error(InvalidHrp(_))` carrying the
    expected and observed HRP.
  - Bech32 / Bech32m variant mismatch → `Error(InvalidChecksum)`
    (the variants share the same wire shape but differ in the
    checksum constant).
  Property-test tooling that consumes `Encoding` (e.g.
  [metamon](https://github.com/nao1215/metamon)'s
  `forall_round_trip`) can now drive every codec — plain and
  checksum-bearing — through one ADT without forking by codec
  module. The README's "Checksum-bearing" section is rewritten to
  lead with the unified API while the per-module
  `yabase/base58check`, `yabase/bech32` decoders remain available
  for callers that need to inspect the embedded metadata
  directly. Six round-trip tests in
  `test/checksum_bearing_adt_test.gleam` lock the new dispatch
  (positive controls + version / HRP / variant mismatch
  rejection). (#65)

### Documentation

- **README**: new "Codec ergonomics" section spells out the
  per-module `encode` return-type asymmetry (`String` vs
  `Result(String, CodecError)`) that arises from genuine encode-
  time preconditions in `z85`, `rfc1924_base85`, `base58check`,
  and `bech32`. The section names every codec by category and
  recommends the unified `yabase.encode` API for callers that
  need a uniform `Result` shape (e.g. property-test tooling).
  The asymmetry itself is unchanged — closing it would require
  a smart-constructor refactor across every Result-returning
  codec, which is a larger breaking change. (#63)

### Fixed

- **Every encoder now rejects sub-byte input** at the boundary
  via the new `yabase/core/guard.assert_byte_aligned` helper, which
  panics when the input `BitArray`'s total bit length is not a
  multiple of 8. Previously the byte-walker pattern
  `<<byte:int, rest:bits>>` used in `base16.encode`,
  `base2.encode`, `base8.encode`, `base64.standard.encode`, and
  most other codecs only matched a full 8-bit prefix; any trailing
  fewer-than-8-bit segment fell through the catch-all branch and
  was **silently dropped**, producing a string that decoded to a
  strictly shorter `BitArray` than the caller supplied. A
  reproducer like `base16.encode(<<0xFF, 0x80, 1:size(3)>>)` lost
  the 3-bit tail without warning. The new guard turns that data
  loss into a loud crash with a diagnostic message
  (`"yabase encode: input must be byte-aligned (a multiple of 8
  bits); got N bits"`). Sub-byte input has always been outside the
  `encode` contract, so the change is API-compatible for every
  caller that was already passing byte-aligned `BitArray`s.
  Affected codecs: `base2`, `base8`, `base10`, `base16`,
  `base32/{rfc4648, hex, crockford, clockwork, zbase32}`, `base36`,
  `base45`, `base58/{bitcoin, flickr}`, `base62`,
  `base64/{standard, urlsafe, nopadding, urlsafe_nopadding, dq}`,
  `base91`, `ascii85`, `adobe_ascii85`. The Result-returning
  codecs (`z85`, `rfc1924_base85`, `base58check`, `bech32`)
  already rejected sub-byte input via their existing length checks
  and are unchanged. (#64)


## [0.14.0] - 2026-05-06

### Fixed

- **base91**: `decode` now silently ignores ASCII whitespace
  (` `, `\t`, `\n`, `\r`, and the CR+LF cluster) instead of
  rejecting it as `InvalidCharacter`. The basE91 reference
  implementation is explicitly lenient about non-alphabet bytes,
  and the reference encoder wraps long output at 76 chars, so any
  caller piping wrapped text used to need a hand-rolled
  `string.replace` shim. (#60)
- **ascii85**: `decode` now skips ASCII whitespace at group
  boundaries and inside groups, mirroring the existing
  `adobe_ascii85` posture (and the historical btoa reference
  decoders, which all ignore whitespace). Production btoa emitters
  routinely wrap output at column 76; rejecting whitespace forced
  every caller to strip it first. (#59)

## [0.13.0] - 2026-05-04

### Documentation

- **readme**: Quick start now ends at the facade encode + decode happy
  path with a single sentence pointing at a new "Notes for production
  code" section near the bottom of the README. The prior `let assert` /
  glinter `assert_ok_pattern = "error"` explanation, and the pointer
  to the `Result`-shaped unified `yabase.encode`, are moved verbatim
  into that later section so first-time readers see the facade success
  path before the policy detail. (#55)

## [0.12.0] - 2026-04-30

### Added

- **JavaScript-target test lane in CI.** CI now runs `gleam test
  --target javascript` against Node.js, exercising the public codec
  surface on JS instead of merely confirming it compiles. The release
  workflow runs the same JS test step before publishing to Hex so the
  release matrix matches CI. (#42)
- **Minimum-supported Node compatibility lane.** The CI and release
  JavaScript matrix now also runs against Node 18 — the support
  floor documented in the README — in addition to the latest-LTS
  lane on Node 22. The two lanes are commented as "support floor"
  and "convenience coverage" so future bumps are intentional. (#47)
- **README's multibase prefix table is now generated from source.**
  The hand-maintained "Multibase prefix coverage" table is replaced
  by a fenced section between `<!-- BEGIN: multibase-prefix-table -->`
  and `<!-- END: multibase-prefix-table -->` whose content is derived
  from `encoding.multibase_prefix`, `encoding.from_multibase_prefix`,
  and `encoding.multibase_name`. A new `test/readme_drift_test.gleam`
  fails CI if the README falls out of sync with the source-of-truth
  functions, and `just gen-readme` (or `gleam run -m yabase/dev/gen_readme`)
  prints the canonical content for paste-update. (#46)
- **Target capability helpers on `yabase/core/encoding`.** New public
  surface lets callers branch on JavaScript safety programmatically
  instead of scraping README caveats:
  - `Target` opaque type with `target_erlang/0` and
    `target_javascript/0` smart constructors
  - `is_javascript_safe(enc: Encoding) -> Bool` — `False` for the
    bignum-backed codecs (`base8`, `base10`, `base32` Crockford /
    CrockfordCheck, `base36`, `base58` Bitcoin / Flickr, `base62`)
    that lose precision past `Number.MAX_SAFE_INTEGER`, `True` for
    every other encoding
  - `supports_target(enc: Encoding, target: Target) -> Bool` —
    always `True` for `target_erlang()`, delegates to
    `is_javascript_safe` for `target_javascript()`
  Useful after `multibase.decode` auto-detects an `Encoding` from a
  prefix supplied by an untrusted source: callers can reject codecs
  the JavaScript target cannot represent without listing them by
  hand. README has a worked dynamic-selection example. (#43)

### Changed

- **JS-target-limited tests are explicitly isolated**, not silently
  skipped. Tests that exercise codecs whose internals rely on
  arbitrary-precision integer arithmetic (base32 Crockford, base58,
  base58check, base36, and the matching multibase prefixes) and
  the `intid` `*_above_cap_test` variants on `int64_max + 1` are
  marked `@target(erlang)`. They remain covered on BEAM and are
  intentionally excluded on JavaScript, where 53-bit `Number`
  precision cannot represent the inputs. The README "Supported
  targets" section documents this policy. (#42)
- **`Decoded` is now `pub opaque type` (BREAKING)**. The
  `multibase.decode/1` (and `yabase.decode_multibase/1`) result is
  still a `Decoded` value, but external callers can no longer pattern
  match on the `Decoded(encoding:, data:)` constructor. Use the new
  accessors instead:
  - `encoding.decoded_encoding(decoded: Decoded) -> Encoding`
  - `encoding.decoded_data(decoded: Decoded) -> BitArray`
  Code that previously wrote
  `let assert Ok(Decoded(encoding: enc, data: payload)) = decode_multibase(...)`
  becomes
  `let assert Ok(d) = decode_multibase(...); let enc = encoding.decoded_encoding(d); let payload = encoding.decoded_data(d)`.
  Tests that only consume the bytes can use `multibase.decode_bytes/1`,
  which returns `Result(BitArray, CodecError)` directly. README and
  `examples/multibase_auto_detect.gleam` are updated. (#45)

## [0.11.0] - 2026-04-30

### Added

- **Strict-canonical decoders for base64 and base32**, opting into the
  RFC 4648 §3.5 rejection of non-canonical encodings (where pad bits
  in a final partial block are non-zero). New surface:
  - `yabase/base64/standard.decode_strict/1` — same shape as `decode/1`
    but returns `Error(NonCanonical)` when the trailing pad bits are
    set
  - `yabase/base32/rfc4648.decode_strict/1` — same shape, with the
    canonical re-encoding compared case-insensitively
  - `yabase/facade.decode_base64_strict/1` and `decode_base32_strict/1`
    re-export the above on the high-level API
  - new `NonCanonical` variant on `CodecError` (minor API
    addition — exhaustive case statements over `CodecError` need a new
    arm)
  Useful for signature verification, content-addressable storage, and
  any audit-style use case where the wire encoding's uniqueness is
  part of the contract. The lenient `decode/1` paths are unchanged
  for backwards compatibility. (#39)

## [0.10.0] - 2026-04-28

### Changed

- **`Encoding` and variant ADTs are now `pub opaque type` (BREAKING)**.
  `Encoding`, `Base32Variant`, `Base58Variant`, `Base64Variant`, and
  `Base85Variant` no longer expose their constructors to package-
  external callers. Code that previously wrote `Base32(RFC4648)` or
  pattern-matched `case enc { Base64(_) -> ... }` will not compile;
  switch construction sites to the smart constructors added in
  v0.9.0 (`encoding.base32_rfc4648()`, `encoding.base64_standard()`,
  …) and replace pattern matches with field access on `Decoded`
  (the `encoding` and `data` fields stay public). Adding a new
  alphabet is now a non-breaking minor instead of a SemVer-major.
  (#32)
- **`yabase/core/dispatcher` removed**. Its `encode/2` and
  `decode_as/2` move into `yabase/core/encoding` (and stay reachable
  via the existing top-level `yabase.encode/2` / `yabase.decode/2`
  facade). External callers using the top-level facade are
  unaffected; callers that imported `yabase/core/dispatcher` directly
  switch to `yabase/core/encoding`. (#32)
- **`CodecError` and Bech32 / Base58Check result types moved to
  `yabase/core/error`**. `import yabase/core/encoding.{type CodecError}`
  keeps working through a type alias, but the constructor
  short-imports (`InvalidCharacter`, `InvalidLength`, `Overflow`,
  `Bech32Decoded`, …) only resolve from `yabase/core/error` now.
  Update import lines accordingly. (#32)

## [0.9.0] - 2026-04-28

### Added

- 25 smart constructors on `yabase/core/encoding` — one per existing
  `Encoding` variant: `base2/0`, `base8/0`, `base10/0`, `base16/0`,
  `base32_rfc4648/0`, `base32_hex/0`, `base32_crockford/0`,
  `base32_crockford_check/0`, `base32_clockwork/0`,
  `base32_z_base32/0`, `base36/0`, `base45/0`, `base58_bitcoin/0`,
  `base58_flickr/0`, `base62/0`, `base64_standard/0`,
  `base64_url_safe/0`, `base64_no_padding/0`,
  `base64_url_safe_no_padding/0`, `base64_dq/0`, `base85_btoa/0`,
  `base85_adobe/0`, `base85_rfc1924/0`, `base85_z85/0`, `base91/0`.
  Each returns the same `Encoding` value as the matching ADT
  constructor (`encoding.base32_rfc4648() == Base32(RFC4648)`), but
  the smart-constructor signature stays stable across releases even
  if the underlying variant ADT changes shape. New 25-test smoke
  module pins that equivalence so a future opaque migration can
  refactor the ADT freely. (#32, partial)

### Notes

- This is the non-breaking first half of #32. The full plan is to
  promote `Encoding` (and `Base32Variant` / `Base58Variant` /
  `Base64Variant` / `Base85Variant`) to `pub opaque type` so external
  callers cannot pattern-match on the constructor list at all. That
  step is BREAKING for any caller that today writes
  `case enc { Base64(_) -> ... }` outside the package, and it
  requires moving the dispatcher and multibase-prefix tables out of
  the `core/dispatcher` and `core/multibase` modules into the type's
  defining module (so the pattern match stays inside the opaque
  boundary). Tracked as a follow-up — landing the smart constructors
  first lets external callers migrate their construction sites
  (`Base32(RFC4648)` → `encoding.base32_rfc4648()`) on the current
  release without waiting for the bigger refactor.

## [0.8.0] - 2026-04-28

### Added

- JavaScript target compilation. `gleam.toml` no longer pins
  `target = "erlang"`, so the package compiles for both Erlang and
  JavaScript. The four `@external(erlang, "erlang", ...)` calls in
  `base91.gleam` were replaced with the cross-target `gleam/int`
  bitwise helpers (no FFI remains in `src/`). CI now runs a
  `Build (JavaScript)` job that verifies the package compiles
  cleanly under `gleam build --target javascript`. (#31)

### Notes

- The Erlang test suite (647 tests) is unaffected. A subset of the
  encodings (base32 Crockford, base58, base36 — anything that uses
  arbitrary-precision integer arithmetic for the bignum-style codecs)
  rely on BEAM bignum semantics and produce wrong values when run
  on JavaScript past `Number.MAX_SAFE_INTEGER`. Those modules still
  compile on JavaScript but their tests are not yet wired into a
  cross-target test run; partitioning the test suite (or porting the
  bignum codecs to a JS-safe representation) is a separate piece of
  follow-up work. base16, base64, base91, base32 RFC4648 and ascii85
  remain JavaScript-safe.

## [0.7.0] - 2026-04-28

### Added

- `yabase/intid` now exposes a bounded decode family:
  `decode_int_base32_rfc4648_bounded`,
  `decode_int_base32_crockford_bounded`,
  `decode_int_base36_bounded`, `decode_int_base58_bounded`,
  `decode_int_base58_flickr_bounded`, and `decode_int_base62_bounded`.
  Each takes `input:` and `max:` labels and returns
  `Error(Overflow)` when the decoded value exceeds `max`. Two cap
  constants are exported alongside: `intid.int64_max` (`2^63 - 1`,
  the signed 64-bit ceiling that SQLite `INTEGER`, Postgres
  `bigserial`, and MySQL `BIGINT` all share) and
  `intid.int53_max` (`2^53 - 1`, `Number.MAX_SAFE_INTEGER` for the
  JavaScript-target boundary). The existing unbounded `decode_int_*`
  family is unchanged: it still accepts strings of any length and
  returns Erlang's bignum, which is the right behaviour when the
  decoded value stays inside the BEAM. The bounded variants exist
  for the case where the value flows into a fixed-width sink — a
  database integer column or a JS `number` — where an unbounded
  bignum surfaces as a driver crash or a silent precision loss
  rather than as a clear `CodecError`. The error contract is
  otherwise identical: `InvalidLength(0)` for empty input,
  `InvalidCharacter` for alphabet violations, then `Overflow` last
  if the value parsed cleanly but exceeds the cap. (#28)

## [0.6.0] - 2026-04-28

### Fixed

- **internal/sha256**: drop the JavaScript-target compile warning
  ("Truncated bit array segment ... 64-bit long int, but on the
  JavaScript target numbers have at most 52 bits") that fired on
  every clean compile of any project depending on this package
  from the JS target. The previous `<<block:bytes-size(64),
  rest:bits>>` segment pattern was misinterpreted by the compiler
  as a 64-bit integer segment; switch `process_blocks` to use
  `bit_array.slice` so the split is expressed in stdlib terms with
  no segment-pattern parsing. Runtime behaviour is unchanged on
  both targets — `process_blocks` still consumes 64-byte blocks
  in source order and feeds the same SHA-256 compression rounds.
  New regression tests pin the SHA-256 output for 65-byte and
  200-byte inputs (the 65-byte case crosses the block boundary
  exactly once, which is where the warning would have masked any
  real corruption). `Base58Check` and `Bech32` round-trips that
  rely on this SHA-256 inner loop are unaffected. (#20)

### Changed

- **base16 (BREAKING)**: `base16.encode` and `facade.encode_base16`
  now emit canonical uppercase hex (`0-9 A-F`) per RFC 4648 §8.
  The previous lowercase output (`"deadbeef"` for `<<0xde, 0xad,
  0xbe, 0xef>>`) departed from the spec's canonical form and broke
  string-equality comparisons against systems that follow it (HTTP
  Signature, Erlang `crypto:hash`'s default uppercase output, IPFS
  multibase prefix `F`, etc.). Callers who specifically need the
  lowercase variant — `sha256sum` shell output, IPFS multibase
  prefix `f`, JWT implementations that emit lowercase digests —
  should switch to `base16.encode_lowercase` /
  `facade.encode_base16_lowercase`. The decoder remains
  case-insensitive, so round-trips work in both directions. The
  multibase encoder still emits the registry-canonical lowercase
  form under prefix `f` (and would emit uppercase under prefix
  `F`, currently unused on the encode side); only the
  unprefixed `base16.encode` path is affected. (#19)

### Documentation

- `yabase/base32/crockford` makes the bignum-shape semantics loud at
  the module level and on `encode/1`. The encoder treats input as a
  big-endian unsigned integer and emits the base-32 representation
  with leading zeros stripped, so output length varies with the
  numeric magnitude of the input rather than its byte length — 5
  random bytes whose top byte is `0x00` round-trip to a 7-character
  string, not 8. Callers who want fixed-length, byte-aligned Base32
  framing (ULID / NanoID / Stripe-style IDs) should use
  `yabase/base32/rfc4648` instead. The pointer is now in both
  docstrings so a reader scanning either surface sees the choice
  immediately. (#22)

### Added

- `bech32.encode_default(hrp, data)` is a convenience wrapper around
  `bech32.encode(Bech32m, hrp, data)` for application authors who want
  a short, copy-pasteable, error-resistant ID with a custom HRP and
  don't need to choose between BIP 173 and BIP 350. The default is
  `Bech32m` (BIP 350) — the strict-checksum variant that every
  non-SegWit-v0 use case should prefer. The variant-explicit
  `encode/3` remains the only correct entry point for SegWit
  witness-program addresses where the caller must distinguish the
  two BIPs. (#21)

## [0.5.0] - 2026-04-27

### Changed

- `bech32.encode` now rejects uppercase or mixed-case HRPs with
  `Error(InvalidHrp("HRP must be lowercase"))` instead of silently
  lowercasing the input. BIP 173 mandates a lowercase HRP, and the
  previous silent normalization could mask bugs where the HRP was used
  as a key or identifier elsewhere (the caller passed `"BC"` but the
  emitted address — and the round-tripped HRP after decode — was
  `"bc"`). **Breaking change** for callers that passed uppercase or
  mixed-case input; lowercase the HRP at the call site if you start from
  a mixed-case identifier. The decoder still accepts an all-uppercase
  Bech32 string as before. (#15)

### Fixed

- `intid.decode_int_*` now reject the empty string with
  `Error(InvalidLength(0))` instead of returning `Ok(0)`. Treating an empty
  input as zero made it impossible for callers to distinguish "no ID was
  supplied" from "the ID is the integer zero", which matters for URL
  routing, form parsing, and database lookups. The byte-oriented decoders
  in `yabase/facade` (e.g. `base62.decode("")`) keep their `Ok(<<>>)`
  round-trip semantics. **Breaking change** for callers that relied on the
  previous `Ok(0)` for empty input — guard the empty case before calling
  `decode_int_*`. (#14)

## [0.4.0] - 2026-04-26

### Added

- New `yabase/intid` module with `encode_int_*` / `decode_int_*`
  helpers for short URL-safe identifier use cases (DB autoincrement
  ids, sequence numbers, hash truncations). Covers Base32 (RFC 4648,
  Crockford), Base36, Base58 (Bitcoin, Flickr), and Base62. Without
  these helpers every caller had to re-implement the same
  `Int -> big-endian bytes -> trim-leading-zero` shim plus the inverse
  for decode (~40 lines per project). `encode_int_*` emits canonical
  form (no leading zero characters); `decode_int_*` is tolerant of
  leading zero characters so externally zero-padded input round-trips
  to the same `Int`. Negative inputs are normalized via
  `int.absolute_value` before encoding. Decode returns
  `Result(Int, CodecError)` to match the rest of the library. (#11)

## [0.3.0] - 2026-04-25

### Fixed

- `decode` for Base64 (Standard, URL-safe, NoPadding, DQ) and
  Base32 (RFC 4648, Hex, Clockwork, z-base-32) now reports
  `InvalidCharacter` with the offending byte and its position when
  the input contains whitespace or other non-alphabet bytes,
  instead of a misleading `InvalidLength` triggered by the
  whitespace shifting the total length off the expected modulus.
  The alphabet check runs before the length check across all of
  these codecs. The behaviour for inputs that genuinely have a
  bad length but only alphabet bytes is unchanged. URL-safe
  no-padding already followed this contract and is unchanged.
  (#7)

### Documentation

- README "Quick start" rewritten to use the `yabase/facade`
  module so the headline example no longer trips the project's own
  `assert_ok_pattern = "error"` glinter rule on the encode side.
  A short note explains the encode/decode asymmetry and points
  readers at the unified API for the runtime-encoding-selection
  case. (#6)

## [0.2.1] - 2026-04-07

### Changed

- Replace all custom `list_reverse` implementations with `list.reverse` from stdlib (14 modules)
- `bignum.encode_int` now uses list accumulator instead of O(n^2) string concatenation
- `bignum.count_leading_char` renamed to `count_leading_zeros_str` and uses `char_value` for zero alias handling (e.g. Crockford O->0)
- Shared `find_index` extracted into `bignum` module; Base58 Bitcoin/Flickr deduplicated
- `z85.list_to_string` uses `string.join` instead of recursive concatenation
- `crockford.string_char_at` and `nopadding.find_char_pos` use `let assert` for unreachable branches
- `verify-readme.sh` uses `trap` cleanup and indentation-safe grep patterns
- Example comments clarified to note they do not produce real Bitcoin addresses

### Fixed

- Base91 EOF decode now flushes one final byte (matching C reference implementation)
- `urlsafe_nopadding.decode` now reports the earliest invalid character, not just `=`
- Crockford case-insensitive test was a tautology (compared same input to itself)
- README `8-to-5 bit` compound modifier hyphenation corrected to `8-to-5-bit`

### Added

- `base58check` middle-position `InvalidCharacter` test

## [0.2.0] - 2026-04-07

### Added

- Base2 (binary string), Base8 (octal), Base10 (decimal) encodings
- Base58 Flickr variant with multibase `Z` prefix
- Crockford Base32 check symbol support via `CrockfordCheck` variant and `encode_check` / `decode_check`
- Multibase prefixes `0` (base2), `7` (base8), `9` (base10), `Z` (base58flickr)
- Ascii85 btoa `y` abbreviation for 4 consecutive spaces (0x20202020)
- Adobe Ascii85 form-feed whitespace handling (PostScript compliance)
- NoPadding Base64 decoders now reject `=` with `InvalidCharacter`
- Shared `internal/bignum` module for radix-based encodings
- NIST test vectors for SHA-256 (448-bit, 896-bit, padding boundary cases)
- Base91 fixed vectors, error cases, and 48/64-byte roundtrip tests
- CI: README code snippet compilation check, examples compile check, OTP 26/27/28 matrix
- Multibase coverage matrix in README
- Examples for JWT, QR, Bitcoin, and multibase use cases
- Leading-zero preservation documented for big-integer encodings

### Changed

- **BREAKING**: `Base58` is now `Base58(Bitcoin)` in the `Encoding` ADT
- **BREAKING**: `Ascii85`, `AdobeAscii85`, `Rfc1924Base85`, `Z85` are now `Base85(Btoa)`, `Base85(Adobe)`, `Base85(Rfc1924)`, `Base85(Z85)`
- **BREAKING**: `yabase.decode_as` renamed to `yabase.decode`
- **BREAKING**: `yabase.encode_with_prefix` / `yabase.decode` (multibase) renamed to `yabase.encode_multibase` / `yabase.decode_multibase`
- **BREAKING**: `bech32.encode(hrp, data)` / `bech32.encode_m(hrp, data)` merged into `bech32.encode(variant, hrp, data)`
- **BREAKING**: `CrockfordCheck` added to `Base32Variant` for unified API access
- Crockford Base32 now uses number encoding per spec (was byte-stream chunking)
- Bech32 module documentation clarified as byte-payload convenience API
- `yabase/core/dispatcher` marked as internal module
- All encoder functions refactored from O(n^2) string concat to O(n) list accumulator

### Fixed

- SHA-256 now uses full 64-bit length in padding (was 32-bit)
- Crockford Base32 encoding now matches the published specification
- Base91 data corruption on inputs longer than ~30 bytes (bigint bit-buffer overflow)
- Adobe Ascii85 now accepts form-feed as whitespace per PostScript spec

## [0.1.0] - 2026-04-06

### Added

- Unified, type-safe `Encoding` type covering 19 binary-to-text encodings
- Three API layers: low-level modules, unified dispatch (`yabase.encode` / `yabase.decode_as`), and facade shortcuts
- Multibase prefix encoding and auto-detection (`yabase.encode_with_prefix` / `yabase.decode`)
- Base16 (hex) encoding and decoding
- Base32 variants: RFC4648, Hex, Crockford, Clockwork, z-base-32
- Base64 variants: Standard, URL-safe, NoPadding, DQ (Dragon Quest hiragana)
- Base36, Base45 (RFC 9285), Base58 (Bitcoin), Base62
- Base91, Ascii85, Adobe Ascii85 (PDF/PostScript), Z85, RFC 1924 Base85
- Base58Check (version byte + SHA-256 double-hash checksum, BIP reference)
- Bech32 (BIP 173) and Bech32m (BIP 350) with separate API (HRP + checksum)
- Pure Gleam SHA-256 implementation for Base58Check checksum computation
- `CodecError` type with specific error variants: `InvalidCharacter`, `InvalidLength`, `Overflow`, `UnsupportedPrefix`, `UnsupportedMultibaseEncoding`, `InvalidChecksum`, `InvalidHrp`
- `Decoded` type for multibase auto-detection results
- `Bech32Decoded` type with HRP, data, and variant auto-detection
- `Base58CheckDecoded` type with version byte and payload
- Input validation: padding position checks (Base32/Base64), trailing data rejection, pure-padding rejection, length constraints (Z85). Note: non-canonical trailing bits in Base32/Base64 padding are accepted per RFC 4648 decoder flexibility; canonicality is not enforced
- 302 tests covering fixed vectors, roundtrips, error cases, and edge cases

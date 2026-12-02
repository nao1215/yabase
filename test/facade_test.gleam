import codec_test_support
import gleam/list
import gleam/string
import yabase.{
  InvalidCharacter, InvalidLength, NonCanonical, UnsupportedMultibaseEncoding,
  UnsupportedPrefix,
}

// Thin wiring tests: verify each facade function delegates correctly.
// Spec-vector tests belong in the individual codec test files.

// --- Roundtrip tests for each facade pair ---

pub fn base2_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base2),
      using: yabase.Base2,
    )
    == Ok(data)
}

pub fn base8_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base8),
      using: yabase.Base8,
    )
    == Ok(data)
}

pub fn base10_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base10),
      using: yabase.Base10,
    )
    == Ok(data)
}

pub fn base16_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base16),
      using: yabase.Base16,
    )
    == Ok(data)
}

// Issue #19: `encode_base16` emits canonical uppercase per RFC 4648
// §8; `encode_base16_lowercase` is the opt-in lowercase variant. The
// decoder is case-insensitive so both round-trip cleanly.
pub fn base16_uppercase_canonical_test() -> Nil {
  assert codec_test_support.encode(
      <<0xde, 0xad, 0xbe, 0xef>>,
      using: yabase.Base16,
    )
    == "DEADBEEF"
}

pub fn base16_lowercase_round_trip_test() -> Nil {
  let data = <<"Hello":utf8>>
  let lowercase = codec_test_support.encode(data, using: yabase.Base16Lowercase)
  assert lowercase == "48656c6c6f"
  assert yabase.decode(lowercase, using: yabase.Base16) == Ok(data)
}

pub fn base32_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base32Rfc4648),
      using: yabase.Base32Rfc4648,
    )
    == Ok(data)
}

pub fn base32_hex_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base32Hex),
      using: yabase.Base32Hex,
    )
    == Ok(data)
}

pub fn base32_crockford_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base32Crockford),
      using: yabase.Base32Crockford,
    )
    == Ok(data)
}

pub fn base32_crockford_check_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base32CrockfordCheck),
      using: yabase.Base32CrockfordCheck,
    )
    == Ok(data)
}

pub fn base32_clockwork_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base32Clockwork),
      using: yabase.Base32Clockwork,
    )
    == Ok(data)
}

pub fn base36_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base36),
      using: yabase.Base36,
    )
    == Ok(data)
}

pub fn base45_roundtrip_test() -> Nil {
  let data = <<"Hello!":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base45),
      using: yabase.Base45,
    )
    == Ok(data)
}

pub fn base58_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base58Bitcoin),
      using: yabase.Base58Bitcoin,
    )
    == Ok(data)
}

pub fn base58_flickr_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base58Flickr),
      using: yabase.Base58Flickr,
    )
    == Ok(data)
}

pub fn base62_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base62),
      using: yabase.Base62,
    )
    == Ok(data)
}

pub fn base64_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base64),
      using: yabase.Base64,
    )
    == Ok(data)
}

pub fn base64_urlsafe_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base64UrlSafe),
      using: yabase.Base64UrlSafe,
    )
    == Ok(data)
}

pub fn base64_nopadding_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base64NoPadding),
      using: yabase.Base64NoPadding,
    )
    == Ok(data)
}

pub fn base64_dq_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base64Dq),
      using: yabase.Base64Dq,
    )
    == Ok(data)
}

pub fn base91_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base91),
      using: yabase.Base91,
    )
    == Ok(data)
}

pub fn ascii85_roundtrip_test() -> Nil {
  let data = <<"test":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Ascii85),
      using: yabase.Ascii85,
    )
    == Ok(data)
}

pub fn z85_roundtrip_test() -> Nil {
  let data = <<0x86, 0x4F, 0xD2, 0x6F>>
  let assert Ok(encoded) = yabase.encode(data, using: yabase.Z85)
  assert yabase.decode(encoded, using: yabase.Z85) == Ok(data)
}

pub fn z85_encode_non_aligned_error_test() -> Nil {
  assert yabase.encode(<<1, 2, 3>>, using: yabase.Z85)
    == Error(InvalidLength(3))
}

pub fn zbase32_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Zbase32),
      using: yabase.Zbase32,
    )
    == Ok(data)
}

pub fn base64_urlsafe_nopadding_roundtrip_test() -> Nil {
  let data = <<"Hello":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.Base64UrlSafeNoPadding),
      using: yabase.Base64UrlSafeNoPadding,
    )
    == Ok(data)
}

pub fn adobe_ascii85_roundtrip_test() -> Nil {
  let data = <<"test":utf8>>
  assert yabase.decode(
      codec_test_support.encode(data, using: yabase.AdobeAscii85),
      using: yabase.AdobeAscii85,
    )
    == Ok(data)
}

pub fn rfc1924_base85_roundtrip_test() -> Nil {
  let data = <<1, 2, 3, 4>>
  let assert Ok(encoded) = yabase.encode(data, using: yabase.Rfc1924Base85)
  assert yabase.decode(encoded, using: yabase.Rfc1924Base85) == Ok(data)
}

// --- decode_strict facade wiring ---

pub fn decode_base64_strict_canonical_test() -> Nil {
  // Canonical encoding of "f" — passes strict.
  assert yabase.decode_base64_strict("Zg==") == Ok(<<"f":utf8>>)
}

pub fn decode_base64_strict_non_canonical_test() -> Nil {
  // Non-canonical (pad bits non-zero) — rejected by strict.
  assert yabase.decode_base64_strict("Zh==") == Error(NonCanonical)
}

pub fn decode_base32_strict_canonical_test() -> Nil {
  assert yabase.decode_base32_strict("MY======") == Ok(<<"f":utf8>>)
}

pub fn decode_base32_strict_non_canonical_test() -> Nil {
  assert yabase.decode_base32_strict("MB======") == Error(NonCanonical)
}

/// Every `Encoding` variant, so a new one cannot skip the table tests below.
fn every_encoding() -> List(yabase.Encoding) {
  [
    yabase.Base2,
    yabase.Base8,
    yabase.Base10,
    yabase.Base16,
    yabase.Base16Lowercase,
    yabase.Base32Rfc4648,
    yabase.Base32Hex,
    yabase.Base32Crockford,
    yabase.Base32CrockfordCheck,
    yabase.Base32Clockwork,
    yabase.Zbase32,
    yabase.Base36,
    yabase.Base45,
    yabase.Base58Bitcoin,
    yabase.Base58Flickr,
    yabase.Base58Check(version: 0),
    yabase.Base62,
    yabase.Base64,
    yabase.Base64UrlSafe,
    yabase.Base64NoPadding,
    yabase.Base64UrlSafeNoPadding,
    yabase.Base64Dq,
    yabase.Ascii85,
    yabase.AdobeAscii85,
    yabase.Rfc1924Base85,
    yabase.Z85,
    yabase.Base91,
    yabase.Bech32Encoding(hrp: "test", variant: yabase.Bech32),
  ]
}

pub fn every_encoding_round_trips_through_encode_and_decode_test() -> Nil {
  let inputs = [<<>>, <<0, 0, 0, 0>>, <<0, 1, 2, 3, 255, 254, 253, 252>>]
  list.each(every_encoding(), fn(encoding) {
    list.each(inputs, fn(data) {
      let assert Ok(text) = yabase.encode(data, using: encoding)
      assert yabase.decode(text, using: encoding) == Ok(data)
    })
  })
}

pub fn every_multibase_encoding_round_trips_with_its_prefix_test() -> Nil {
  let data = <<0, 1, 2, 3, 255, 254, 253, 252>>
  list.each(every_encoding(), fn(encoding) {
    case yabase.multibase_prefix(encoding) {
      Error(Nil) -> {
        assert yabase.encode_multibase(data, using: encoding)
          == Error(
            UnsupportedMultibaseEncoding(yabase.encoding_to_string(encoding)),
          )
      }
      Ok(prefix) -> {
        // Both hexadecimal prefixes select `Base16` when decoding.
        let decoded_as = case encoding {
          yabase.Base16Lowercase -> yabase.Base16
          other -> other
        }
        let assert Ok(text) = yabase.encode_multibase(data, using: encoding)
        assert string.starts_with(text, prefix)
        assert yabase.encoding_from_multibase_prefix(prefix) == Ok(decoded_as)
        assert yabase.decode_multibase(text)
          == Ok(yabase.Decoded(encoding: decoded_as, data: data))
      }
    }
  })
}

pub fn decode_errors_name_the_problem_test() -> Nil {
  assert yabase.decode("0g", using: yabase.Base16)
    == Error(InvalidCharacter(character: "g", position: 1))
  assert yabase.decode("abc", using: yabase.Base16)
    == Error(InvalidLength(length: 3))
  assert yabase.decode("MZXW6===!", using: yabase.Base32Rfc4648)
    == Error(InvalidCharacter(character: "!", position: 8))
  assert yabase.decode("CPNMU===!", using: yabase.Base32Hex)
    == Error(InvalidCharacter(character: "!", position: 8))
  assert yabase.decode_multibase("?abc") == Error(UnsupportedPrefix("?"))
}

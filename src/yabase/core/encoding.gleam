//// The encoding API of yabase 0.25 and earlier, kept so that code written
//// against it still compiles. Every function calls the `yabase` module, which
//// new code uses directly.

import gleam/result
import gleam/string
import yabase
import yabase/core/error

/// The error type of `encode` and `decode_as`.
@deprecated("Use CodecError in the yabase module")
pub type CodecError =
  error.CodecError

/// Has no public values. It described the Base32 alphabets.
@deprecated("Use the Base32 variants of Encoding in the yabase module")
pub type Base32Variant

/// Has no public values. It described the Base64 alphabets.
@deprecated("Use the Base64 variants of Encoding in the yabase module")
pub type Base64Variant

/// Has no public values. It described the Base58 alphabets.
@deprecated("Use the Base58 variants of Encoding in the yabase module")
pub type Base58Variant

/// Has no public values. It described the Base85 alphabets.
@deprecated("Use Ascii85, AdobeAscii85, Rfc1924Base85 or Z85 in the yabase module")
pub type Base85Variant

/// A supported encoding. Use `yabase.Encoding` instead.
pub opaque type Encoding {
  Encoding(selection: yabase.Encoding)
}

/// Decoded bytes with their detected encoding. Use `yabase.Decoded` instead.
pub opaque type Decoded {
  Decoded(encoding: Encoding, data: BitArray)
}

@deprecated("Use Decoded in the yabase module")
@internal
pub fn make_decoded(encoding: Encoding, data: BitArray) -> Decoded {
  Decoded(encoding:, data:)
}

/// The encoding detected when this value was decoded.
@deprecated("Use the encoding field of Decoded in the yabase module")
pub fn decoded_encoding(decoded: Decoded) -> Encoding {
  decoded.encoding
}

/// The decoded bytes.
@deprecated("Use the data field of Decoded in the yabase module")
pub fn decoded_data(decoded: Decoded) -> BitArray {
  decoded.data
}

/// Select `yabase.Base2`.
@deprecated("Use Base2 in the yabase module")
pub fn base2() -> Encoding {
  Encoding(yabase.Base2)
}

/// Select `yabase.Base8`.
@deprecated("Use Base8 in the yabase module")
pub fn base8() -> Encoding {
  Encoding(yabase.Base8)
}

/// Select `yabase.Base10`.
@deprecated("Use Base10 in the yabase module")
pub fn base10() -> Encoding {
  Encoding(yabase.Base10)
}

/// Select `yabase.Base16`.
@deprecated("Use Base16 in the yabase module")
pub fn base16() -> Encoding {
  Encoding(yabase.Base16)
}

/// Select `yabase.Base32Rfc4648`.
@deprecated("Use Base32Rfc4648 in the yabase module")
pub fn base32_rfc4648() -> Encoding {
  Encoding(yabase.Base32Rfc4648)
}

/// Select `yabase.Base32Hex`.
@deprecated("Use Base32Hex in the yabase module")
pub fn base32_hex() -> Encoding {
  Encoding(yabase.Base32Hex)
}

/// Select `yabase.Base32Crockford`.
@deprecated("Use Base32Crockford in the yabase module")
pub fn base32_crockford() -> Encoding {
  Encoding(yabase.Base32Crockford)
}

/// Select `yabase.Base32CrockfordCheck`.
@deprecated("Use Base32CrockfordCheck in the yabase module")
pub fn base32_crockford_check() -> Encoding {
  Encoding(yabase.Base32CrockfordCheck)
}

/// Select `yabase.Base32Clockwork`.
@deprecated("Use Base32Clockwork in the yabase module")
pub fn base32_clockwork() -> Encoding {
  Encoding(yabase.Base32Clockwork)
}

/// Select `yabase.Zbase32`.
@deprecated("Use Zbase32 in the yabase module")
pub fn base32_z_base32() -> Encoding {
  Encoding(yabase.Zbase32)
}

/// Select `yabase.Base36`.
@deprecated("Use Base36 in the yabase module")
pub fn base36() -> Encoding {
  Encoding(yabase.Base36)
}

/// Select `yabase.Base45`.
@deprecated("Use Base45 in the yabase module")
pub fn base45() -> Encoding {
  Encoding(yabase.Base45)
}

/// Select `yabase.Base58Bitcoin`.
@deprecated("Use Base58Bitcoin in the yabase module")
pub fn base58_bitcoin() -> Encoding {
  Encoding(yabase.Base58Bitcoin)
}

/// Select `yabase.Base58Flickr`.
@deprecated("Use Base58Flickr in the yabase module")
pub fn base58_flickr() -> Encoding {
  Encoding(yabase.Base58Flickr)
}

/// Select `yabase.Base62`.
@deprecated("Use Base62 in the yabase module")
pub fn base62() -> Encoding {
  Encoding(yabase.Base62)
}

/// Select `yabase.Base64`.
@deprecated("Use Base64 in the yabase module")
pub fn base64_standard() -> Encoding {
  Encoding(yabase.Base64)
}

/// Select `yabase.Base64UrlSafe`.
@deprecated("Use Base64UrlSafe in the yabase module")
pub fn base64_url_safe() -> Encoding {
  Encoding(yabase.Base64UrlSafe)
}

/// Select `yabase.Base64NoPadding`.
@deprecated("Use Base64NoPadding in the yabase module")
pub fn base64_no_padding() -> Encoding {
  Encoding(yabase.Base64NoPadding)
}

/// Select `yabase.Base64UrlSafeNoPadding`.
@deprecated("Use Base64UrlSafeNoPadding in the yabase module")
pub fn base64_url_safe_no_padding() -> Encoding {
  Encoding(yabase.Base64UrlSafeNoPadding)
}

/// Select `yabase.Base64Dq`.
@deprecated("Use Base64Dq in the yabase module")
pub fn base64_dq() -> Encoding {
  Encoding(yabase.Base64Dq)
}

/// Select `yabase.Ascii85`.
@deprecated("Use Ascii85 in the yabase module")
pub fn base85_btoa() -> Encoding {
  Encoding(yabase.Ascii85)
}

/// Select `yabase.AdobeAscii85`.
@deprecated("Use AdobeAscii85 in the yabase module")
pub fn base85_adobe() -> Encoding {
  Encoding(yabase.AdobeAscii85)
}

/// Select `yabase.Rfc1924Base85`.
@deprecated("Use Rfc1924Base85 in the yabase module")
pub fn base85_rfc1924() -> Encoding {
  Encoding(yabase.Rfc1924Base85)
}

/// Select `yabase.Z85`.
@deprecated("Use Z85 in the yabase module")
pub fn base85_z85() -> Encoding {
  Encoding(yabase.Z85)
}

/// Select `yabase.Base91`.
@deprecated("Use Base91 in the yabase module")
pub fn base91() -> Encoding {
  Encoding(yabase.Base91)
}

/// Select `yabase.Base58Check(version)`.
@deprecated("Use Base58Check(version) in the yabase module")
pub fn base58_check(version: Int) -> Encoding {
  Encoding(yabase.Base58Check(version))
}

/// Select `yabase.Bech32Encoding(hrp, Bech32)`.
@deprecated("Use Bech32Encoding(hrp, Bech32) in the yabase module")
pub fn bech32(hrp: String) -> Encoding {
  Encoding(yabase.Bech32Encoding(hrp, yabase.Bech32))
}

/// Select `yabase.Bech32Encoding(hrp, Bech32m)`.
@deprecated("Use Bech32Encoding(hrp, Bech32m) in the yabase module")
pub fn bech32m(hrp: String) -> Encoding {
  Encoding(yabase.Bech32Encoding(hrp, yabase.Bech32m))
}

/// A Gleam compilation target. Every encoding in the `yabase` module supports
/// both, so new code needs no replacement.
pub opaque type Target {
  Erlang
  JavaScript
}

/// The Erlang target.
@deprecated("Remove the check, every encoding in the yabase module supports Erlang")
pub fn target_erlang() -> Target {
  Erlang
}

/// The JavaScript target.
@deprecated("Remove the check, every encoding in the yabase module supports JavaScript")
pub fn target_javascript() -> Target {
  JavaScript
}

/// Always `True`.
@deprecated("Remove the check, every encoding in the yabase module supports JavaScript")
pub fn is_javascript_safe(_encoding: Encoding) -> Bool {
  True
}

/// Always `True`.
@deprecated("Remove the check, every encoding in the yabase module supports both targets")
pub fn supports_target(_encoding: Encoding, _target: Target) -> Bool {
  True
}

/// The integer codec of an encoding, as returned by `int_codec`.
pub type IntCodec {
  IntBase10
  IntBase16
  IntBase32Rfc4648
  IntBase32Crockford
  IntBase32CrockfordCheck
  IntBase36
  IntBase58Bitcoin
  IntBase58Flickr
  IntBase58Check(version: Int)
  IntBase62
  /// The encoding has no integer form; `name` identifies it.
  IntCodecUnsupported(name: String)
}

/// Describe the integer codec of an encoding.
@deprecated("Use encode_int or decode_int in the yabase module")
pub fn int_codec(encoding: Encoding) -> IntCodec {
  case encoding.selection {
    yabase.Base10 -> IntBase10
    yabase.Base16 | yabase.Base16Lowercase -> IntBase16
    yabase.Base32Rfc4648 -> IntBase32Rfc4648
    yabase.Base32Crockford -> IntBase32Crockford
    yabase.Base32CrockfordCheck -> IntBase32CrockfordCheck
    yabase.Base36 -> IntBase36
    yabase.Base58Bitcoin -> IntBase58Bitcoin
    yabase.Base58Flickr -> IntBase58Flickr
    yabase.Base58Check(version) -> IntBase58Check(version)
    yabase.Base62 -> IntBase62
    yabase.Base2 -> IntCodecUnsupported("Base2")
    yabase.Base8 -> IntCodecUnsupported("Base8")
    yabase.Base32Hex -> IntCodecUnsupported("Base32(Hex)")
    yabase.Base32Clockwork -> IntCodecUnsupported("Base32(Clockwork)")
    yabase.Zbase32 -> IntCodecUnsupported("Base32(ZBase32)")
    yabase.Base45 -> IntCodecUnsupported("Base45")
    yabase.Base64 -> IntCodecUnsupported("Base64(Standard)")
    yabase.Base64UrlSafe -> IntCodecUnsupported("Base64(UrlSafe)")
    yabase.Base64NoPadding -> IntCodecUnsupported("Base64(NoPadding)")
    yabase.Base64UrlSafeNoPadding ->
      IntCodecUnsupported("Base64(UrlSafeNoPadding)")
    yabase.Base64Dq -> IntCodecUnsupported("Base64(DQ)")
    yabase.Ascii85 -> IntCodecUnsupported("Base85(Btoa)")
    yabase.AdobeAscii85 -> IntCodecUnsupported("Base85(Adobe)")
    yabase.Rfc1924Base85 -> IntCodecUnsupported("Base85(Rfc1924)")
    yabase.Z85 -> IntCodecUnsupported("Base85(Z85)")
    yabase.Base91 -> IntCodecUnsupported("Base91")
    yabase.Bech32Encoding(_, _) -> IntCodecUnsupported("Bech32")
  }
}

/// Encode whole bytes. Input with a partial byte returns
/// `InvalidLength(bit_size)`.
@deprecated("Use encode in the yabase module, which takes the data first")
pub fn encode(
  encoding: Encoding,
  data: BitArray,
) -> Result(String, error.CodecError) {
  yabase.encode(data, using: encoding.selection)
  |> result.map_error(to_old_error(_, error.Overflow))
}

/// Decode text.
@deprecated("Use decode in the yabase module, which takes the text first")
pub fn decode_as(
  encoding: Encoding,
  value: String,
) -> Result(BitArray, error.CodecError) {
  yabase.decode(value, using: encoding.selection)
  |> result.map_error(to_old_error(_, error.InvalidChecksum))
}

// Express an error with the variants that existed in 0.25. An encoding with
// an invalid Base58Check version overflowed when encoding and failed the
// checksum comparison when decoding, so the caller picks `invalid_version`.
fn to_old_error(
  codec_error: yabase.CodecError,
  invalid_version: error.CodecError,
) -> error.CodecError {
  case codec_error {
    yabase.InvalidCharacter(character, position) ->
      error.InvalidCharacter(character, position)
    yabase.InvalidLength(length) -> error.InvalidLength(length)
    yabase.Overflow -> error.Overflow
    yabase.UnsupportedPrefix(prefix) -> error.UnsupportedPrefix(prefix)
    yabase.UnsupportedMultibaseEncoding(name) ->
      error.UnsupportedMultibaseEncoding(name)
    yabase.InvalidChecksum -> error.InvalidChecksum
    yabase.InvalidHrp(reason) -> error.InvalidHrp(reason)
    yabase.NonCanonical -> error.NonCanonical
    yabase.UnsupportedForInt(name) -> error.UnsupportedForInt(name)
    yabase.NegativeValue(value) -> error.NegativeValue(value)
    yabase.UnalignedInput(bit_size) -> error.InvalidLength(bit_size)
    yabase.InvalidVersion(_) -> invalid_version
    yabase.UnexpectedVersion(_, _) -> error.InvalidChecksum
    yabase.UnexpectedHrp(expected, actual) ->
      error.InvalidHrp("expected " <> expected <> ", got " <> actual)
    yabase.UnexpectedBech32Variant(_, _) -> error.InvalidChecksum
    yabase.MixedCase -> error.InvalidCharacter("mixed-case", 0)
    yabase.NonZeroPadding -> error.InvalidCharacter("non-zero padding", 0)
    yabase.MissingDelimiter("<~", position) ->
      error.InvalidCharacter("<", position)
    yabase.MissingDelimiter(_, position) ->
      error.InvalidCharacter("~", position)
  }
}

/// The canonical multibase prefix, or `Error(Nil)` when there is none.
@deprecated("Use multibase_prefix in the yabase module")
pub fn multibase_prefix(encoding: Encoding) -> Result(String, Nil) {
  yabase.multibase_prefix(encoding.selection)
}

/// Look up the encoding of a multibase prefix.
@deprecated("Use encoding_from_multibase_prefix in the yabase module")
pub fn from_multibase_prefix(prefix: String) -> Result(Encoding, Nil) {
  yabase.encoding_from_multibase_prefix(prefix) |> result.map(Encoding)
}

/// The display name of an encoding.
@deprecated("Use encoding_to_string in the yabase module")
pub fn multibase_name(encoding: Encoding) -> String {
  yabase.encoding_to_string(encoding.selection)
}

/// Lowercase text whose multibase prefix is a lowercase `f`, `c` or `t`.
@deprecated("Use encode_multibase in the yabase module, which does this itself")
pub fn normalise_for_multibase_prefix(
  encoding: Encoding,
  encoded: String,
) -> String {
  case yabase.multibase_prefix(encoding.selection) {
    Ok("f") | Ok("c") | Ok("t") -> string.lowercase(encoded)
    _ -> encoded
  }
}

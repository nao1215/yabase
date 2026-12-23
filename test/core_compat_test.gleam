//// The deprecated `yabase/core/encoding` and `yabase/core/error` modules keep
//// the results of yabase 0.25. Expected values were written by 0.25.0. The
//// functions are bound as externals because calling a deprecated function
//// directly is a warning, and CI builds with warnings as errors.

import gleam/list
import gleam/string
import yabase/core/encoding.{
  type Decoded, type Encoding, type IntCodec, type Target,
}
import yabase/core/error.{type CodecError}

const hello = <<"Hello, yabase!!!":utf8>>

pub fn encodings_match_0_25_test() -> Nil {
  use #(codec, wire, name, prefix, integer) <- list.each([
    #(
      base2(),
      "01001000011001010110110001101100011011110010110000100000011110010110000101100010011000010111001101100101001000010010000100100001",
      "base2",
      Ok("0"),
      encoding.IntCodecUnsupported("Base2"),
    ),
    #(
      base8(),
      "1103126615433626040362605423027154510220441",
      "base8",
      Ok("7"),
      encoding.IntCodecUnsupported("Base8"),
    ),
    #(
      base10(),
      "96231036770510888541543044252604375329",
      "base10",
      Ok("9"),
      encoding.IntBase10,
    ),
    #(
      base16(),
      "48656C6C6F2C20796162617365212121",
      "base16",
      Ok("f"),
      encoding.IntBase16,
    ),
    #(
      base32_rfc4648(),
      "JBSWY3DPFQQHSYLCMFZWKIJBEE======",
      "base32pad",
      Ok("c"),
      encoding.IntBase32Rfc4648,
    ),
    #(
      base32_hex(),
      "91IMOR3F5GG7IOB2C5PMA89144======",
      "base32hexpad",
      Ok("t"),
      encoding.IntCodecUnsupported("Base32(Hex)"),
    ),
    #(
      base32_crockford(),
      "28CNP6RVSC41WP2RK1EDJJ2891",
      "base32crockford",
      Error(Nil),
      encoding.IntBase32Crockford,
    ),
    #(
      base32_crockford_check(),
      "28CNP6RVSC41WP2RK1EDJJ28912",
      "base32crockford-check",
      Error(Nil),
      encoding.IntBase32CrockfordCheck,
    ),
    #(
      base32_clockwork(),
      "91JPRV3F5GG7JRB2C5SPA89144",
      "base32clockwork",
      Error(Nil),
      encoding.IntCodecUnsupported("Base32(Clockwork)"),
    ),
    #(
      base32_z_base32(),
      "jb1sa5dxfoo81amncf3skejbrr",
      "base32z",
      Ok("h"),
      encoding.IntCodecUnsupported("Base32(ZBase32)"),
    ),
    #(
      base36(),
      "4aaozkf3yfzmttr9klacj0v8h",
      "base36",
      Ok("k"),
      encoding.IntBase36,
    ),
    #(
      base45(),
      "%69 VDK2EX440ECHECEZCL84",
      "base45",
      Ok("R"),
      encoding.IntCodecUnsupported("Base45"),
    ),
    #(
      base58_bitcoin(),
      "9wWTEnNWQVTQaCeZKyVomJ",
      "base58btc",
      Ok("z"),
      encoding.IntBase58Bitcoin,
    ),
    #(
      base58_flickr(),
      "9WvseMnvpuspzcDyjYuNLi",
      "base58flickr",
      Ok("Z"),
      encoding.IntBase58Flickr,
    ),
    #(
      base62(),
      "2CbnUNVivqt7ng9tfdp8CX",
      "base62",
      Error(Nil),
      encoding.IntBase62,
    ),
    #(
      base64_standard(),
      "SGVsbG8sIHlhYmFzZSEhIQ==",
      "base64pad",
      Ok("M"),
      encoding.IntCodecUnsupported("Base64(Standard)"),
    ),
    #(
      base64_url_safe(),
      "SGVsbG8sIHlhYmFzZSEhIQ==",
      "base64urlpad",
      Ok("U"),
      encoding.IntCodecUnsupported("Base64(UrlSafe)"),
    ),
    #(
      base64_no_padding(),
      "SGVsbG8sIHlhYmFzZSEhIQ",
      "base64",
      Ok("m"),
      encoding.IntCodecUnsupported("Base64(NoPadding)"),
    ),
    #(
      base64_url_safe_no_padding(),
      "SGVsbG8sIHlhYmFzZSEhIQ",
      "base64url",
      Ok("u"),
      encoding.IntCodecUnsupported("Base64(UrlSafeNoPadding)"),
    ),
    #(
      base64_dq(),
      "てきにがふきびがけくよめのらかずはておめけち・・",
      "base64dq",
      Error(Nil),
      encoding.IntCodecUnsupported("Base64(DQ)"),
    ),
    #(
      base85_btoa(),
      "87cURD_*#V@:EYdAK`3?",
      "ascii85",
      Error(Nil),
      encoding.IntCodecUnsupported("Base85(Btoa)"),
    ),
    #(
      base85_adobe(),
      "<~87cURD_*#V@:EYdAK`3?~>",
      "adobe-ascii85",
      Error(Nil),
      encoding.IntCodecUnsupported("Base85(Adobe)"),
    ),
    #(
      base85_rfc1924(),
      "NM&qnZ!92rVPau(Wg#IU",
      "rfc1924-base85",
      Error(Nil),
      encoding.IntCodecUnsupported("Base85(Rfc1924)"),
    ),
    #(
      base85_z85(),
      "nm=QNz.92RvpAU^wG-iu",
      "z85",
      Error(Nil),
      encoding.IntCodecUnsupported("Base85(Z85)"),
    ),
    #(
      base91(),
      ">OwJh>}AOhR*BT=!2upB",
      "base91",
      Error(Nil),
      encoding.IntCodecUnsupported("Base91"),
    ),
    #(
      base58_check(0),
      "121Vw54zR9xZuhbQHTPZ8ymbLcVGA",
      "base58check",
      Error(Nil),
      encoding.IntBase58Check(0),
    ),
    #(
      bech32("bc"),
      "bc1fpjkcmr09ss8jctzv9ek2gfpyyju4vum",
      "bech32",
      Error(Nil),
      encoding.IntCodecUnsupported("Bech32"),
    ),
    #(
      bech32m("bc"),
      "bc1fpjkcmr09ss8jctzv9ek2gfpyy8q9qee",
      "bech32m",
      Error(Nil),
      encoding.IntCodecUnsupported("Bech32"),
    ),
  ])
  assert encode(codec, hello) == Ok(wire)
  assert decode_as(codec, wire) == Ok(hello)
  assert multibase_name(codec) == name
  assert multibase_prefix(codec) == prefix
  assert int_codec(codec) == integer
  assert is_javascript_safe(codec)
  assert supports_target(codec, target_erlang())
  assert supports_target(codec, target_javascript())
  let decoded = make_decoded(codec, hello)
  assert decoded_encoding(decoded) == codec
  assert decoded_data(decoded) == hello
}

pub fn multibase_prefixes_match_0_25_test() -> Nil {
  use #(prefixes, codec) <- list.each([
    #("0", base2()),
    #("7", base8()),
    #("9", base10()),
    #("fF", base16()),
    #("cCbB", base32_rfc4648()),
    #("tTvV", base32_hex()),
    #("kK", base36()),
    #("R", base45()),
    #("z", base58_bitcoin()),
    #("Z", base58_flickr()),
    #("h", base32_z_base32()),
    #("M", base64_standard()),
    #("m", base64_no_padding()),
    #("U", base64_url_safe()),
    #("u", base64_url_safe_no_padding()),
  ])
  use prefix <- list.each(string.to_graphemes(prefixes))
  assert from_multibase_prefix(prefix) == Ok(codec)
}

pub fn unknown_multibase_prefixes_are_rejected_test() -> Nil {
  use prefix <- list.each(["", "ff", "x", "é"])
  assert from_multibase_prefix(prefix) == Error(Nil)
}

pub fn only_lowercase_prefixes_lowercase_their_payload_test() -> Nil {
  use #(codec, expected) <- list.each([
    #(base16(), "ab"),
    #(base32_rfc4648(), "ab"),
    #(base32_hex(), "ab"),
    #(base36(), "aB"),
    #(base64_standard(), "aB"),
    #(base91(), "aB"),
  ])
  assert normalise_for_multibase_prefix(codec, "aB") == expected
}

pub fn encode_errors_use_the_0_25_variants_test() -> Nil {
  use #(codec, data, expected) <- list.each([
    // UnalignedInput
    #(base64_standard(), <<1:size(9)>>, error.InvalidLength(9)),
    #(base85_z85(), <<1:size(33)>>, error.InvalidLength(33)),
    #(base85_z85(), <<1, 2, 3>>, error.InvalidLength(3)),
    // InvalidVersion
    #(base58_check(256), <<1>>, error.Overflow),
    #(base58_check(-1), <<1>>, error.Overflow),
    #(bech32("BC"), <<1>>, error.InvalidHrp("HRP must be lowercase")),
  ])
  assert encode(codec, data) == Error(expected)
}

pub fn decode_errors_use_the_0_25_variants_test() -> Nil {
  use #(codec, text, expected) <- list.each([
    #(base16(), "0!", error.InvalidCharacter("!", 1)),
    #(base16(), "0", error.InvalidLength(1)),
    #(base85_z85(), "#####", error.Overflow),
    #(base58_check(0), "18AV53L", error.InvalidChecksum),
    // UnexpectedVersion and InvalidVersion
    #(base58_check(1), "18AV53K", error.InvalidChecksum),
    #(base58_check(256), "18AV53K", error.InvalidChecksum),
    // UnexpectedHrp and UnexpectedBech32Variant
    #(bech32("bc"), "a12uel5l", error.InvalidHrp("expected bc, got a")),
    #(bech32m("a"), "a12uel5l", error.InvalidChecksum),
    // MixedCase and NonZeroPadding
    #(bech32("a"), "a12UEL5L", error.InvalidCharacter("mixed-case", 0)),
    #(
      bech32("bc"),
      "bc1qpdt29jm",
      error.InvalidCharacter("non-zero padding", 0),
    ),
    // MissingDelimiter
    #(base85_adobe(), "87cURD", error.InvalidCharacter("<", 0)),
    #(base85_adobe(), "<~87cURD", error.InvalidCharacter("~", 8)),
  ])
  assert decode_as(codec, text) == Error(expected)
}

@external(erlang, "yabase@core@encoding", "base2")
@external(javascript, "./yabase/core/encoding.mjs", "base2")
fn base2() -> Encoding

@external(erlang, "yabase@core@encoding", "base8")
@external(javascript, "./yabase/core/encoding.mjs", "base8")
fn base8() -> Encoding

@external(erlang, "yabase@core@encoding", "base10")
@external(javascript, "./yabase/core/encoding.mjs", "base10")
fn base10() -> Encoding

@external(erlang, "yabase@core@encoding", "base16")
@external(javascript, "./yabase/core/encoding.mjs", "base16")
fn base16() -> Encoding

@external(erlang, "yabase@core@encoding", "base32_rfc4648")
@external(javascript, "./yabase/core/encoding.mjs", "base32_rfc4648")
fn base32_rfc4648() -> Encoding

@external(erlang, "yabase@core@encoding", "base32_hex")
@external(javascript, "./yabase/core/encoding.mjs", "base32_hex")
fn base32_hex() -> Encoding

@external(erlang, "yabase@core@encoding", "base32_crockford")
@external(javascript, "./yabase/core/encoding.mjs", "base32_crockford")
fn base32_crockford() -> Encoding

@external(erlang, "yabase@core@encoding", "base32_crockford_check")
@external(javascript, "./yabase/core/encoding.mjs", "base32_crockford_check")
fn base32_crockford_check() -> Encoding

@external(erlang, "yabase@core@encoding", "base32_clockwork")
@external(javascript, "./yabase/core/encoding.mjs", "base32_clockwork")
fn base32_clockwork() -> Encoding

@external(erlang, "yabase@core@encoding", "base32_z_base32")
@external(javascript, "./yabase/core/encoding.mjs", "base32_z_base32")
fn base32_z_base32() -> Encoding

@external(erlang, "yabase@core@encoding", "base36")
@external(javascript, "./yabase/core/encoding.mjs", "base36")
fn base36() -> Encoding

@external(erlang, "yabase@core@encoding", "base45")
@external(javascript, "./yabase/core/encoding.mjs", "base45")
fn base45() -> Encoding

@external(erlang, "yabase@core@encoding", "base58_bitcoin")
@external(javascript, "./yabase/core/encoding.mjs", "base58_bitcoin")
fn base58_bitcoin() -> Encoding

@external(erlang, "yabase@core@encoding", "base58_flickr")
@external(javascript, "./yabase/core/encoding.mjs", "base58_flickr")
fn base58_flickr() -> Encoding

@external(erlang, "yabase@core@encoding", "base62")
@external(javascript, "./yabase/core/encoding.mjs", "base62")
fn base62() -> Encoding

@external(erlang, "yabase@core@encoding", "base64_standard")
@external(javascript, "./yabase/core/encoding.mjs", "base64_standard")
fn base64_standard() -> Encoding

@external(erlang, "yabase@core@encoding", "base64_url_safe")
@external(javascript, "./yabase/core/encoding.mjs", "base64_url_safe")
fn base64_url_safe() -> Encoding

@external(erlang, "yabase@core@encoding", "base64_no_padding")
@external(javascript, "./yabase/core/encoding.mjs", "base64_no_padding")
fn base64_no_padding() -> Encoding

@external(erlang, "yabase@core@encoding", "base64_url_safe_no_padding")
@external(javascript, "./yabase/core/encoding.mjs", "base64_url_safe_no_padding")
fn base64_url_safe_no_padding() -> Encoding

@external(erlang, "yabase@core@encoding", "base64_dq")
@external(javascript, "./yabase/core/encoding.mjs", "base64_dq")
fn base64_dq() -> Encoding

@external(erlang, "yabase@core@encoding", "base85_btoa")
@external(javascript, "./yabase/core/encoding.mjs", "base85_btoa")
fn base85_btoa() -> Encoding

@external(erlang, "yabase@core@encoding", "base85_adobe")
@external(javascript, "./yabase/core/encoding.mjs", "base85_adobe")
fn base85_adobe() -> Encoding

@external(erlang, "yabase@core@encoding", "base85_rfc1924")
@external(javascript, "./yabase/core/encoding.mjs", "base85_rfc1924")
fn base85_rfc1924() -> Encoding

@external(erlang, "yabase@core@encoding", "base85_z85")
@external(javascript, "./yabase/core/encoding.mjs", "base85_z85")
fn base85_z85() -> Encoding

@external(erlang, "yabase@core@encoding", "base91")
@external(javascript, "./yabase/core/encoding.mjs", "base91")
fn base91() -> Encoding

@external(erlang, "yabase@core@encoding", "base58_check")
@external(javascript, "./yabase/core/encoding.mjs", "base58_check")
fn base58_check(version: Int) -> Encoding

@external(erlang, "yabase@core@encoding", "bech32")
@external(javascript, "./yabase/core/encoding.mjs", "bech32")
fn bech32(hrp: String) -> Encoding

@external(erlang, "yabase@core@encoding", "bech32m")
@external(javascript, "./yabase/core/encoding.mjs", "bech32m")
fn bech32m(hrp: String) -> Encoding

@external(erlang, "yabase@core@encoding", "encode")
@external(javascript, "./yabase/core/encoding.mjs", "encode")
fn encode(encoding: Encoding, data: BitArray) -> Result(String, CodecError)

@external(erlang, "yabase@core@encoding", "decode_as")
@external(javascript, "./yabase/core/encoding.mjs", "decode_as")
fn decode_as(encoding: Encoding, value: String) -> Result(BitArray, CodecError)

@external(erlang, "yabase@core@encoding", "multibase_name")
@external(javascript, "./yabase/core/encoding.mjs", "multibase_name")
fn multibase_name(encoding: Encoding) -> String

@external(erlang, "yabase@core@encoding", "multibase_prefix")
@external(javascript, "./yabase/core/encoding.mjs", "multibase_prefix")
fn multibase_prefix(encoding: Encoding) -> Result(String, Nil)

@external(erlang, "yabase@core@encoding", "from_multibase_prefix")
@external(javascript, "./yabase/core/encoding.mjs", "from_multibase_prefix")
fn from_multibase_prefix(prefix: String) -> Result(Encoding, Nil)

@external(erlang, "yabase@core@encoding", "normalise_for_multibase_prefix")
@external(javascript, "./yabase/core/encoding.mjs", "normalise_for_multibase_prefix")
fn normalise_for_multibase_prefix(encoding: Encoding, encoded: String) -> String

@external(erlang, "yabase@core@encoding", "int_codec")
@external(javascript, "./yabase/core/encoding.mjs", "int_codec")
fn int_codec(encoding: Encoding) -> IntCodec

@external(erlang, "yabase@core@encoding", "is_javascript_safe")
@external(javascript, "./yabase/core/encoding.mjs", "is_javascript_safe")
fn is_javascript_safe(encoding: Encoding) -> Bool

@external(erlang, "yabase@core@encoding", "target_erlang")
@external(javascript, "./yabase/core/encoding.mjs", "target_erlang")
fn target_erlang() -> Target

@external(erlang, "yabase@core@encoding", "target_javascript")
@external(javascript, "./yabase/core/encoding.mjs", "target_javascript")
fn target_javascript() -> Target

@external(erlang, "yabase@core@encoding", "supports_target")
@external(javascript, "./yabase/core/encoding.mjs", "supports_target")
fn supports_target(encoding: Encoding, target: Target) -> Bool

@external(erlang, "yabase@core@encoding", "make_decoded")
@external(javascript, "./yabase/core/encoding.mjs", "make_decoded")
fn make_decoded(encoding: Encoding, data: BitArray) -> Decoded

@external(erlang, "yabase@core@encoding", "decoded_encoding")
@external(javascript, "./yabase/core/encoding.mjs", "decoded_encoding")
fn decoded_encoding(decoded: Decoded) -> Encoding

@external(erlang, "yabase@core@encoding", "decoded_data")
@external(javascript, "./yabase/core/encoding.mjs", "decoded_data")
fn decoded_data(decoded: Decoded) -> BitArray

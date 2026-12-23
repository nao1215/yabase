//// Error and result types for code written against yabase 0.25 and earlier.
//// New code uses `CodecError` and the other types of the `yabase` module.

/// Errors returned by `yabase/core/encoding`. Use `yabase.CodecError` instead.
pub type CodecError {
  /// Input contains a character not in the encoding's alphabet.
  InvalidCharacter(character: String, position: Int)
  /// Input length is not valid for the encoding.
  InvalidLength(length: Int)
  /// Decoded value or version byte is out of range.
  Overflow
  /// An unknown multibase prefix was encountered during decode.
  UnsupportedPrefix(prefix: String)
  /// An encoding has no assigned multibase prefix.
  UnsupportedMultibaseEncoding(encoding_name: String)
  /// Checksum, version or Bech32 variant verification failed.
  InvalidChecksum
  /// Invalid or unexpected human-readable part in Bech32 or Bech32m.
  InvalidHrp(reason: String)
  /// The decoded bytes are valid but the text is not the canonical form.
  NonCanonical
  /// The encoding has no integer form.
  UnsupportedForInt(encoding_name: String)
  /// An integer encoder received a negative value.
  NegativeValue(value: Int)
}

/// Bech32 checksum variant. Use `yabase.Bech32Variant` instead.
pub type Bech32Variant {
  /// The original BIP 173 checksum.
  Bech32
  /// The BIP 350 checksum.
  Bech32m
}

/// Result of decoding a Bech32 or Bech32m string.
@deprecated("Use Bech32Decoded in the yabase module")
pub type Bech32Decoded {
  Bech32Decoded(hrp: String, data: BitArray, variant: Bech32Variant)
}

/// Result of decoding a Base58Check string.
@deprecated("Use Base58CheckDecoded in the yabase module")
pub type Base58CheckDecoded {
  Base58CheckDecoded(version: Int, payload: BitArray)
}

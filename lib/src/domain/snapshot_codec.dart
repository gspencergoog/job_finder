/// Compressed URL-hash and JSON snapshot codec with strict size bounds.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'models.dart';
import 'seed_catalog.dart';

/// Result of encoding a state or role bundle into a URL fragment.
sealed class EncodeResult {
  const EncodeResult();
}

/// Encoding fit within [DefaultSnapshotCodec.maxUrlFragmentChars].
final class EncodeUrlOk extends EncodeResult {
  const EncodeUrlOk(this.hashFragment);

  /// Encoded hash fragment starting with `#s=` or `#b=`.
  final String hashFragment;
}

/// Encoded URL exceeded [DefaultSnapshotCodec.maxUrlFragmentChars].
final class EncodeOverflowToJson extends EncodeResult {
  const EncodeOverflowToJson({
    required this.jsonFallback,
    required this.encodedChars,
  });

  /// Canonical JSON fallback for clipboard copy or `.json` file export.
  final String jsonFallback;

  /// Length of the encoded URL fragment that exceeded the limit.
  final int encodedChars;
}

/// Typed result of decoding a URL fragment or JSON string.
sealed class DecodeResult<T> {
  const DecodeResult();
}

/// Decoding succeeded and produced a validated [value].
final class DecodeOk<T> extends DecodeResult<T> {
  const DecodeOk(this.value);

  final T value;
}

/// Decoding failed with a structured [kind] and user-facing [message].
final class DecodeErr<T> extends DecodeResult<T> {
  const DecodeErr(this.kind, this.message);

  final CodecErrorKind kind;
  final String message;
}

/// Wire contract for URL-hash snapshots (`#s=`), role bundles (`#b=`),
/// and clipboard/email JSON blobs.
abstract interface class SnapshotCodec {
  EncodeResult encodeSnapshot(
    UserState state, {
    bool includeResumeEdits = false,
  });

  DecodeResult<UserState> decodeSnapshot(String hashPayload);

  EncodeResult encodeBundle(RoleBundle bundle);

  DecodeResult<RoleBundle> decodeBundle(String hashPayload);

  String encodeJson(
    UserState state, {
    bool includeResumeEdits = false,
    bool pretty = true,
  });

  DecodeResult<UserState> decodeJson(String rawText);
}

/// Default zlib + base64url + JSON codec using `package:archive` bounded
/// inflation (`maxOutputSize: 262144`).
class DefaultSnapshotCodec implements SnapshotCodec {
  const DefaultSnapshotCodec();

  /// Maximum encoded `#s=` or `#b=` fragment length before falling back to JSON.
  static const int maxUrlFragmentChars = 2000;

  /// Pre-decode character ceiling on incoming raw URL hash strings.
  static const int maxIncomingHashChars = 4096;

  /// Hard byte limit for inflated zlib payloads and raw JSON strings (256 KB).
  static const int maxPayloadBytes = 262144;

  static const String snapshotPrefix = '#s=';
  static const String bundlePrefix = '#b=';

  @override
  EncodeResult encodeSnapshot(
    UserState state, {
    bool includeResumeEdits = false,
  }) {
    final jsonString = encodeJson(
      state,
      includeResumeEdits: includeResumeEdits,
      pretty: false,
    );
    return _encodeToHash(
      prefix: snapshotPrefix,
      compactJson: jsonString,
      prettyFallbackJson: encodeJson(
        state,
        includeResumeEdits: includeResumeEdits,
        pretty: true,
      ),
    );
  }

  @override
  DecodeResult<UserState> decodeSnapshot(String hashPayload) {
    final inflated = _decodeHashPayload(hashPayload, prefix: snapshotPrefix);
    return switch (inflated) {
      DecodeErr<String>(:final kind, :final message) => DecodeErr<UserState>(
        kind,
        message,
      ),
      DecodeOk<String>(:final value) => decodeJson(value),
    };
  }

  @override
  EncodeResult encodeBundle(RoleBundle bundle) {
    final compact = jsonEncode(bundle.toJson());
    final pretty = const JsonEncoder.withIndent('  ').convert(bundle.toJson());
    return _encodeToHash(
      prefix: bundlePrefix,
      compactJson: compact,
      prettyFallbackJson: pretty,
    );
  }

  @override
  DecodeResult<RoleBundle> decodeBundle(String hashPayload) {
    final inflated = _decodeHashPayload(hashPayload, prefix: bundlePrefix);
    return switch (inflated) {
      DecodeErr<String>(:final kind, :final message) => DecodeErr<RoleBundle>(
        kind,
        message,
      ),
      DecodeOk<String>(:final value) => _parseBundleJson(value),
    };
  }

  @override
  String encodeJson(
    UserState state, {
    bool includeResumeEdits = false,
    bool pretty = true,
  }) {
    final map = state.toJson(includeResumeEdits: includeResumeEdits);
    if (pretty) {
      return const JsonEncoder.withIndent('  ').convert(map);
    }
    return jsonEncode(map);
  }

  @override
  DecodeResult<UserState> decodeJson(String rawText) {
    final cleaned = _stripCodeFences(rawText);
    if (cleaned.isEmpty) {
      return const DecodeErr<UserState>(
        CodecErrorKind.malformedPayload,
        'Input is empty. Paste a JSON snapshot to inspect it.',
      );
    }
    final byteLength = utf8.encode(cleaned).length;
    if (byteLength > maxPayloadBytes) {
      return const DecodeErr<UserState>(
        CodecErrorKind.payloadTooLarge,
        'Snapshot exceeds the 256 KB size limit.',
      );
    }
    final parsed = _parseJsonObject(cleaned);
    if (parsed is DecodeErr<Map<String, Object?>>) {
      return DecodeErr<UserState>(parsed.kind, parsed.message);
    }
    final map = (parsed as DecodeOk<Map<String, Object?>>).value;
    final versionError = _validateSchemaVersion<UserState>(map);
    if (versionError != null) return versionError;
    return DecodeOk<UserState>(
      UserState.fromJson(map, trackDefaults: SeedCatalog.trackDefaults),
    );
  }

  EncodeResult _encodeToHash({
    required String prefix,
    required String compactJson,
    required String prettyFallbackJson,
  }) {
    final utf8Bytes = utf8.encode(compactJson);
    final compressed = const ZLibEncoder().encodeBytes(utf8Bytes);
    final encoded = base64UrlEncode(compressed).replaceAll('=', '');
    final fragment = '$prefix$encoded';
    if (fragment.length > maxUrlFragmentChars) {
      return EncodeOverflowToJson(
        jsonFallback: prettyFallbackJson,
        encodedChars: fragment.length,
      );
    }
    return EncodeUrlOk(fragment);
  }

  DecodeResult<String> _decodeHashPayload(
    String rawFragment, {
    required String prefix,
  }) {
    final trimmed = rawFragment.trim();
    if (trimmed.length > maxIncomingHashChars) {
      return const DecodeErr<String>(
        CodecErrorKind.payloadTooLarge,
        'Shared URL fragment exceeds the 4,096-character limit.',
      );
    }
    final token = trimmed.startsWith(prefix)
        ? trimmed.substring(prefix.length)
        : trimmed;
    if (token.isEmpty) {
      return const DecodeErr<String>(
        CodecErrorKind.malformedPayload,
        'Shared link payload is empty.',
      );
    }
    final Uint8List compressed;
    try {
      compressed = base64Url.decode(base64Url.normalize(token));
    } on FormatException {
      return const DecodeErr<String>(
        CodecErrorKind.malformedPayload,
        'Shared link appears truncated or invalid.',
      );
    }
    try {
      final inflated = const ZLibDecoder().decodeBytes(
        compressed,
        verify: true,
        throwOnError: true,
        maxOutputSize: maxPayloadBytes,
      );
      return DecodeOk<String>(utf8.decode(inflated));
    } on ArchiveLimitException {
      return const DecodeErr<String>(
        CodecErrorKind.payloadTooLarge,
        'Shared payload exceeds the 256 KB decompressed limit.',
      );
    } on Object {
      return const DecodeErr<String>(
        CodecErrorKind.corruptedData,
        'Shared link data is corrupted and could not be decompressed.',
      );
    }
  }

  DecodeResult<RoleBundle> _parseBundleJson(String rawJson) {
    final parsed = _parseJsonObject(rawJson);
    if (parsed is DecodeErr<Map<String, Object?>>) {
      return DecodeErr<RoleBundle>(parsed.kind, parsed.message);
    }
    final map = (parsed as DecodeOk<Map<String, Object?>>).value;
    final versionError = _validateSchemaVersion<RoleBundle>(map);
    if (versionError != null) return versionError;
    return DecodeOk<RoleBundle>(
      RoleBundle.fromJson(map, trackDefaults: SeedCatalog.trackDefaults),
    );
  }

  DecodeResult<Map<String, Object?>> _parseJsonObject(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map) {
        return const DecodeErr<Map<String, Object?>>(
          CodecErrorKind.malformedPayload,
          'Expected a JSON object.',
        );
      }
      return DecodeOk<Map<String, Object?>>(<String, Object?>{
        for (final entry in decoded.entries)
          if (entry.key is String) entry.key as String: entry.value,
      });
    } on FormatException {
      return const DecodeErr<Map<String, Object?>>(
        CodecErrorKind.corruptedData,
        'JSON could not be parsed. Check that the entire block was copied.',
      );
    }
  }

  DecodeErr<T>? _validateSchemaVersion<T>(Map<String, Object?> map) {
    final sv = map['sv'];
    if (sv is! int) {
      return DecodeErr<T>(
        CodecErrorKind.malformedPayload,
        'Missing or invalid schemaVersion ("sv").',
      );
    }
    if (sv > UserState.currentSchemaVersion) {
      return DecodeErr<T>(
        CodecErrorKind.unsupportedSchema,
        'This snapshot uses schema v$sv, which requires a newer version of the app.',
      );
    }
    if (sv < 1) {
      return DecodeErr<T>(
        CodecErrorKind.unsupportedSchema,
        'Unsupported schema version v$sv.',
      );
    }
    return null;
  }

  String _stripCodeFences(String rawText) {
    var trimmed = rawText.trim();
    if (!trimmed.startsWith('```')) return trimmed;
    final firstNewline = trimmed.indexOf('\n');
    if (firstNewline == -1) return trimmed;
    trimmed = trimmed.substring(firstNewline + 1);
    if (trimmed.endsWith('```')) {
      trimmed = trimmed.substring(0, trimmed.length - 3);
    }
    return trimmed.trim();
  }
}

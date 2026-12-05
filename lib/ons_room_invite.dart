import 'dart:math';

/// Identifies a voice room, not an authorization token or proof of ownership.
abstract final class OnsRoomInvite {
  static final _pattern = RegExp(r'^(?:ons[-_])([0-9a-f]{1,8}|[0-9a-f]{16})$');

  static String? parse(String value) {
    final match = _pattern.firstMatch(value.trim().toLowerCase());
    return match == null ? null : 'ons_${match[1]}';
  }

  static String display(String roomId) =>
      'ONS-${roomId.substring(4).toUpperCase()}';

  static String generate({Random? random}) {
    final source = random ?? Random.secure();
    final hex = List.generate(
      16,
      (_) => source.nextInt(16).toRadixString(16),
    ).join();
    return 'ons_$hex';
  }

  /// Preserve the identifiers of rooms created before invitation codes existed.
  static String legacyRoomId(String name) {
    var hash = 2166136261;
    for (final unit in name.codeUnits) {
      hash = ((hash ^ unit) * 16777619) & 0xffffffff;
    }
    return 'ons_${hash.toRadixString(16)}';
  }

  static const allowedMicCounts = [4, 6, 8, 12];
  static const defaultMicCount = 8;

  static int validateMicCount(int? value) =>
      allowedMicCounts.contains(value) ? value! : defaultMicCount;
}

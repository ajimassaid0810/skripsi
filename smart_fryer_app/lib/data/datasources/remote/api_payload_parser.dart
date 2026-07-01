import 'dart:convert';

dynamic decodeApiPayload(dynamic payload) {
  if (payload is String) {
    final value = payload.trim();
    if (value.isEmpty) return null;
    return jsonDecode(value);
  }

  return payload;
}

dynamic unwrapData(dynamic payload) {
  final decoded = decodeApiPayload(payload);

  if (decoded is Map && decoded.containsKey('data')) {
    return decoded['data'];
  }

  return decoded;
}

List<dynamic> asListPayload(dynamic payload, {List<String> keys = const []}) {
  final decoded = unwrapData(payload);

  if (decoded is List<dynamic>) {
    return decoded;
  }

  if (decoded is Map) {
    for (final key in [...keys, 'items', 'results', 'records']) {
      if (!decoded.containsKey(key)) continue;

      final value = decoded[key];
      if (value is List<dynamic>) {
        return value;
      }

      if (value is Map || value is String) {
        final nested = asListPayload(value, keys: keys);
        if (nested.isNotEmpty) return nested;
      }
    }
  }

  return const [];
}

Map<String, dynamic> asObjectPayload(
  dynamic payload, {
  List<String> keys = const [],
}) {
  final decoded = unwrapData(payload);

  if (decoded is Map) {
    for (final key in keys) {
      if (decoded[key] is Map || decoded[key] is String) {
        return asStringKeyMap(decoded[key]);
      }
    }

    return asStringKeyMap(decoded);
  }

  return const {};
}

Map<String, dynamic> asStringKeyMap(dynamic payload) {
  final decoded = decodeApiPayload(payload);

  if (decoded is Map<String, dynamic>) {
    return decoded;
  }

  if (decoded is Map) {
    return decoded.map((key, value) => MapEntry(key.toString(), value));
  }

  return const {};
}

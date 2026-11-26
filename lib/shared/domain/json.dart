/// Small helpers for reading backend JSON safely.
library;

typedef Json = Map<String, dynamic>;

int readInt(Json j, String k, [int fallback = 0]) {
  final v = j[k];
  if (v is int) return v;
  if (v is num) return v.round();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

double readDouble(Json j, String k, [double fallback = 0]) {
  final v = j[k];
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

String readString(Json j, String k, [String fallback = '']) => j[k]?.toString() ?? fallback;

String? readStringOrNull(Json j, String k) => j[k]?.toString();

bool readBool(Json j, String k, [bool fallback = false]) {
  final v = j[k];
  if (v is bool) return v;
  if (v is String) return v == 'true';
  return fallback;
}

DateTime readDate(Json j, String k) => DateTime.tryParse(readString(j, k))?.toLocal() ?? DateTime.fromMillisecondsSinceEpoch(0);

DateTime? readDateOrNull(Json j, String k) => DateTime.tryParse(readString(j, k))?.toLocal();

T readEnum<T extends Enum>(Json j, String k, List<T> values, T fallback) {
  final name = readString(j, k);
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

List<Json> readList(Json j, String k) => (j[k] as List? ?? const []).whereType<Map>().map((e) => Json.from(e)).toList();

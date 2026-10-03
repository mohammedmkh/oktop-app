import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:uuid/uuid.dart';

/// The id of this phone for the backend (`device.id` at login): a UUIDv7 made once and kept.
class DeviceIdProvider {
  DeviceIdProvider(this._cache);

  final CacheHelper _cache;
  static const _key = 'deviceId';

  Future<String> get() async {
    final saved = _cache.getDataString(key: _key);
    if (saved != null) return saved;
    final id = const Uuid().v7();
    await _cache.saveData(key: _key, value: id);
    return id;
  }
}

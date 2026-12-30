import 'package:shared_preferences/shared_preferences.dart';

/// Preferences that hold [values] and nothing on the disk.
Future<SharedPreferences> memoryPreferences([
  Map<String, Object> values = const {},
]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

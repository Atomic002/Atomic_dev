import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late SharedPreferences _prefs;
  
  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }
  
  // Save data
  Future<bool> saveString(String key, String value) async {
    return await _prefs.setString(key, value);
  }
  
  // Get data
  String? getString(String key) {
    return _prefs.getString(key);
  }
  
  // Remove data
  Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }
  
  // Clear all
  Future<bool> clear() async {
    return await _prefs.clear();
  }
}
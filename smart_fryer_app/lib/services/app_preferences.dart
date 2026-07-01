import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

/// Service untuk menyimpan dan membaca konfigurasi app dari SharedPreferences.
class AppPreferences {
  AppPreferences._();

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConfig.keyBaseUrl) ?? ApiConfig.defaultBaseUrl;
  }

  static Future<String> getEsp32Url() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConfig.keyEsp32Url) ?? ApiConfig.defaultEsp32Url;
  }

  static Future<String> getDeviceCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConfig.keyDeviceCode) ?? ApiConfig.defaultDeviceCode;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConfig.keyBaseUrl, url.trim());
  }

  static Future<void> setEsp32Url(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConfig.keyEsp32Url, url.trim());
  }

  static Future<void> setDeviceCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConfig.keyDeviceCode, code.trim());
  }
}

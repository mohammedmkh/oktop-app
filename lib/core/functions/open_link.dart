import 'package:flutter/services.dart';
import 'package:oktop_app/core/utils/dial_code.dart';

/// Opens a link with the phone's own app (see `MainActivity.kt`): `tel:` opens the dialer, `https://wa.me/…` WhatsApp.
/// `false` when nothing could open it.
abstract class OpenLink {
  static const _channel = MethodChannel('zadah/open');

  static Future<bool> open(String url) async {
    try {
      return await _channel.invokeMethod<bool>('open', url) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> call(String phone) => open('tel:${_digits(phone)}');

  /// A WhatsApp message, ready to send. Without a number WhatsApp asks whom to send it to.
  static Future<bool> whatsapp(String text, {String phone = ''}) => open(
      'https://wa.me/${internationalPhone(phone)}?text=${Uri.encodeComponent(text)}');

  /// A PDF the app wrote, to the phone's PDF viewer (which saves and prints) or straight to WhatsApp.
  static Future<bool> pdf(String path, {bool whatsapp = false}) async {
    try {
      return await _channel.invokeMethod<bool>(
              'pdf', {'path': path, 'whatsapp': whatsapp}) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// A file the app wrote, kept in the phone's Download folder (older phones ask where). Where it went
  /// (`Download/<name>`, or `picked` when the person chose the place), `null` when it was not saved.
  static Future<String?> saveDownload(String path,
      {required String name, required String mime}) async {
    try {
      return await _channel.invokeMethod<String>(
          'saveDownload', {'path': path, 'name': name, 'mime': mime});
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static String _digits(String v) => v.replaceAll(RegExp(r'[^0-9+]'), '');
}

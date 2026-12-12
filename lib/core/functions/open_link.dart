import 'package:flutter/services.dart';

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
      'https://wa.me/${_international(phone)}?text=${Uri.encodeComponent(text)}');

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

  static String _digits(String v) => v.replaceAll(RegExp(r'[^0-9+]'), '');

  /// `0599…` (Palestine) becomes `970599…`; `+970…` loses its plus. wa.me wants the number without `+` or `00`.
  static String _international(String phone) {
    var d = _digits(phone).replaceAll('+', '');
    if (d.startsWith('00')) d = d.substring(2);
    if (d.startsWith('05')) d = '970${d.substring(1)}';
    return d;
  }
}

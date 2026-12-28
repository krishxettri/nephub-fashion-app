import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';

class ExternalActions {
  static Future<bool> openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openWhatsApp({String message = ''}) async {
    final encoded = Uri.encodeComponent(
      message.isEmpty ? 'Hello NepHub Fashion Qatar, I have a question.' : message,
    );
    final url = 'https://wa.me/${AppConfig.supportPhoneDigits}?text=$encoded';
    return openUrl(url);
  }

  static Future<bool> callSupport() async {
    final uri = Uri(scheme: 'tel', path: AppConfig.supportPhone.replaceAll(' ', ''));
    return launchUrl(uri);
  }

  static Future<bool> emailSupport({String subject = 'NepHub Fashion Inquiry'}) async {
    final uri = Uri(
      scheme: 'mailto',
      path: AppConfig.supportEmail,
      query: 'subject=${Uri.encodeComponent(subject)}',
    );
    return launchUrl(uri);
  }
}

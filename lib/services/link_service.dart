import 'package:url_launcher/url_launcher.dart';

/// Opens web pages (privacy policy, terms) behind an interface
/// (CLAUDE.md §3), so tests never start a browser.
abstract interface class LinkService {
  /// True if a browser or app took the link.
  Future<bool> open(Uri uri);
}

class DeviceLinkService implements LinkService {
  const DeviceLinkService();

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      // No browser, or no plugin (tests): callers fall back to in-app text.
      return false;
    }
  }
}

/// Records links; [result] decides whether opening "worked".
class FakeLinkService implements LinkService {
  FakeLinkService({this.result = true});

  final bool result;
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return result;
  }
}

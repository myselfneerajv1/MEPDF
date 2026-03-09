/// Route path constants for GoRouter navigation.
///
/// All route strings live here to prevent typos.
/// Reference: TAD §routing
library;

class RoutePaths {
  RoutePaths._();

  // ── Shell (Bottom Nav) ──
  static const String home = '/';
  static const String browser = '/browser';
  static const String tools = '/tools';
  static const String settings = '/settings';

  // ── PDF Viewer / Editor ──
  static const String viewer = '/viewer'; // + ?path=...
  static const String editor = '/editor'; // + ?path=...

  // ── Tools ──
  static const String merge = '/tools/merge';
  static const String split = '/tools/split';
  static const String compress = '/tools/compress';
  static const String imageToPdf = '/tools/image-to-pdf';
  static const String pdfToImage = '/tools/pdf-to-image';
  static const String scan = '/tools/scan';
  static const String encrypt = '/tools/encrypt';
  static const String watermark = '/tools/watermark';

  // ── Other ──
  static const String paywall = '/paywall';
  static const String about = '/about';
}

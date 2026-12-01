import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/api_client.dart';
import '../core/native_bridge.dart';
import '../l10n/l10n.dart';
import '../ui/components.dart';
import '../ui/screen_kit.dart';
import '../ui/theme.dart';
import 'safety_screen.dart';

/// Builds the camera view; calls [onCode] with the text of each QR found. Injectable so widget tests need no camera.
typedef QrScannerBuilder = Widget Function(BuildContext context, void Function(String code) onCode);
/// Picks a picture and reads the QR in it: the QR text, '' = picture without a QR, null = nothing picked.
typedef QrImageReader = Future<String?> Function();

/// 20.5: scan a QR BEFORE paying. A UPI QR (upi://pay...) goes to the UPI check (/scan/upi: collect request, AutoPay,
/// brand name on a personal ID, community reports); a web link goes to the link check (/scan/url). Nothing is paid
/// or opened from here. The camera is asked for only when this screen opens (mobile_scanner asks Android).
class QrScanScreen extends StatefulWidget {
  final ApiClient? api;
  final QrScannerBuilder? scanner;
  /// true = opened from the UPI check screen: give the code back to it instead of showing a result here
  final bool returnCode;
  /// owner request 2026-11-29: check a QR from a screenshot / photo too (injectable for tests)
  final QrImageReader? imageReader;
  const QrScanScreen({super.key, this.api, this.scanner, this.returnCode = false, this.imageReader});
  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> with WidgetsBindingObserver {
  late final ApiClient _api = widget.api ?? ApiClient.instance;
  /// review 20.5: own controller, restarted when the user comes back from Settings (camera allowed there)
  MobileScannerController? _cam;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.scanner == null) _cam = MobileScannerController();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cam?.dispose();
    super.dispose();
  }

  /// Device 2026-12-01 (24 h battery check): with the scan screen left open in the background the camera plugin kept the
  /// motion sensor on for ~15 h. Stop it whenever the app leaves the screen (not on "inactive" - the camera permission
  /// dialog causes that), start it again on return.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed && _code == null) _cam?.start().catchError((_) {});
    if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) _cam?.stop().catchError((_) {});
  }
  String? _code; // first QR seen; the camera result is ignored after that until "Scan again"
  Map<String, dynamic>? _link; // /scan/url answer
  bool _busy = false;
  String? _error;

  /// /scan/upi accepts up to 2000 characters; a longer "payment" QR is not normal - said so, never sent.
  static const maxPayload = 2000;
  static bool isUpi(String c) => c.trim().toLowerCase().startsWith('upi:');
  /// review 20.5: any other scheme (intent:, javascript:, file:, tel:, sms:, market:, WIFI: ...) hands control to
  /// another app or a setting - "do not open", never "plain text".
  static bool isOtherApp(String c) {
    final t = c.trim().toLowerCase();
    return !isUpi(t) && !isLink(t) && RegExp(r'^[a-z][a-z0-9+.\-]*:').hasMatch(t);
  }
  static bool tooLong(String c) => c.length > maxPayload;
  static bool isLink(String c) {
    final t = c.trim().toLowerCase();
    return t.startsWith('http://') || t.startsWith('https://') || t.startsWith('www.');
  }

  Future<void> _onCode(String code) async {
    if (_code != null || !mounted) return;
    setState(() { _code = code; _error = null; _link = null; });
    if (widget.returnCode) { Navigator.pop(context, code); return; }
    if (tooLong(code)) return; // shown as "too long - suspicious", never sent
    if (isUpi(code)) {
      await Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => UpiCheckScreen(api: widget.api, initial: code, autoCheck: true)));
      return;
    }
    if (isLink(code)) {
      setState(() => _busy = true);
      try {
        final url = code.trim().toLowerCase().startsWith('www.') ? 'https://${code.trim()}' : code.trim();
        final r = await _api.scanUrl(url, 'qr');
        if (mounted) setState(() => _link = r);
      } catch (_) {
        if (mounted) setState(() => _error = context.l10n.safeCheckFailed);
      }
      if (mounted) setState(() => _busy = false);
    }
  }

  void _again() => setState(() { _code = null; _link = null; _error = null; _noQrInImage = false; });

  bool _noQrInImage = false;

  /// The QR in a picture the user chose (WhatsApp screenshot of a "payment QR" ...): same checks as a camera scan.
  Future<String?> _readImage() async {
    final path = await NativeBridge.pickImage();
    if (path == null) return null;
    final c = _cam ?? MobileScannerController(autoStart: false);
    try {
      final r = await c.analyzeImage(path);
      return r?.barcodes.map((b) => b.rawValue).whereType<String>().where((v) => v.isNotEmpty).firstOrNull ?? '';
    } catch (_) {
      return '';
    } finally {
      if (c != _cam) c.dispose();
    }
  }

  Future<void> _fromImage() async {
    setState(() => _noQrInImage = false);
    final v = await (widget.imageReader ?? _readImage)();
    if (!mounted || v == null) return;
    if (v.isEmpty) { setState(() => _noQrInImage = true); return; }
    await _onCode(v);
  }

  Widget _camera(BuildContext context) {
    final l = context.l10n;
    if (widget.scanner != null) return widget.scanner!(context, _onCode);
    return MobileScanner(
      controller: _cam,
      onDetect: (capture) {
        final v = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
        if (v != null && v.isNotEmpty) _onCode(v);
      },
      errorBuilder: (c, e) => Container(
        color: Colors.black, padding: const EdgeInsets.all(20), alignment: Alignment.center,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.no_photography_rounded, color: Colors.white, size: 40),
          const SizedBox(height: 12),
          Text(e.errorCode == MobileScannerErrorCode.permissionDenied ? l.qrNoCamera : l.qrCameraError,
              key: const Key('qr-camera-error'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
          if (e.errorCode == MobileScannerErrorCode.permissionDenied) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: () => NativeBridge.openAppPermissions('com.fraudshield.app'), child: Text(l.qrOpenSettings)),
          ],
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final code = _code;
    final r = _link;
    final v = r?['verdict'] as String?;
    final hi = Localizations.localeOf(context).languageCode == 'hi';
    final List reasons = (hi ? (r?['reasonsHi'] as List?) : null) ?? (r?['reasons'] as List?) ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l.qrTitle)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        IntroBanner(icon: Icons.qr_code_scanner_rounded, feature: Feature.web, text: l.qrIntro),
        if (code == null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(height: 320, child: Semantics(label: l.qrCameraLabel, child: _camera(context))),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(key: const Key('qr-from-image'), onPressed: _fromImage,
              icon: const Icon(Icons.photo_library_outlined), label: Text(l.qrFromImage)),
          if (_noQrInImage)
            Padding(padding: const EdgeInsets.only(top: 8),
                child: Text(l.qrNoQrInImage, key: const Key('qr-no-qr'), style: TextStyle(color: Tone.warn.fg(context)))),
        ] else ...[
          Card(child: ListTile(
            leading: const Icon(Icons.qr_code_2_rounded),
            title: Text(l.qrFound),
            subtitle: Text(code, key: const Key('qr-code-text'), maxLines: 3, overflow: TextOverflow.ellipsis),
          )),
          if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!)),
          if (tooLong(code))
            NoticeCard(key: const Key('qr-too-long'), icon: Icons.report_rounded, tone: Tone.danger,
                title: l.qrTooLongTitle, body: l.qrTooLongBody)
          else if (isOtherApp(code))
            NoticeCard(key: const Key('qr-other-app'), icon: Icons.app_blocking_rounded, tone: Tone.danger,
                title: l.qrOtherAppTitle, body: l.qrOtherAppBody)
          else if (!isUpi(code) && !isLink(code))
            NoticeCard(key: const Key('qr-plain'), icon: Icons.info_outline_rounded, tone: Tone.info,
                title: l.qrPlainTitle, body: l.qrPlainBody),
          if (r != null)
            VerdictCard(
              key: Key('qr-verdict-$v'),
              tone: toneOfVerdict(v),
              headline: v == 'MALICIOUS' ? l.qrLinkBad : v == 'SUSPICIOUS' ? l.qrLinkSusp : l.qrLinkSafe,
              children: [
                if (r['impersonatedBrand'] is String && r['officialUrl'] is String)
                  Text(l.qrLinkFakeBrand(r['impersonatedBrand'] as String, r['officialUrl'] as String),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                for (final reason in reasons) Padding(padding: const EdgeInsets.only(top: 6), child: Text('• $reason')),
              ],
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(key: const Key('qr-again'), onPressed: _again,
              icon: const Icon(Icons.qr_code_scanner_rounded), label: Text(l.qrAgain)),
        ],
      ]),
    );
  }
}

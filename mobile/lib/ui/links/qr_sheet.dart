import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/server.dart';
import '../kit/button.dart';
import '../kit/copy_button.dart';
import '../kit/sheet.dart';
import '../theme.dart';

Future<void> showQr(BuildContext context, String code) =>
    showSnipSheet(context, title: 'QR code', builder: (_) => _Qr(code));

class _Qr extends StatelessWidget {
  const _Qr(this.code);

  final String code;

  /// A 1024 pixel picture with the white edge that scanners need.
  Future<Uint8List> _png() async {
    const size = 1024.0;
    const edge = 112.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
      ..translate(edge, edge);
    QrPainter(
      data: '${shortUrl(code)}',
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.M,
      gapless: true,
    ).paint(canvas, const Size.square(size - 2 * edge));
    final image = await recorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<void> _share(BuildContext context) async {
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final png = await _png();
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(png, mimeType: 'image/png')],
        fileNameOverrides: ['snip-$code.png'],
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 6),
      Center(
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            border: Border.all(color: context.tone.line),
            borderRadius: BorderRadius.circular(14),
          ),
          child: QrImageView(
            data: '${shortUrl(code)}',
            size: 208,
            padding: EdgeInsets.zero,
            errorCorrectionLevel: QrErrorCorrectLevel.M,
            semanticsLabel: 'QR code for ${shortLabel(code)}',
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        shortLabel(code),
        style: context.styles.strong,
        textAlign: TextAlign.center,
      ),
      if (isLocalServer) ...[
        const SizedBox(height: 6),
        Text(
          'This address only works on the computer that runs Snip, so another phone can scan the code but can’t open the link.',
          style: context.styles.small,
          textAlign: TextAlign.center,
        ),
      ],
      const SizedBox(height: 20),
      Builder(
        builder: (context) => SnipButton(
          'Save or share image',
          icon: LucideIcons.share,
          kind: ButtonKind.primary,
          large: true,
          onPressed: () => _share(context),
        ),
      ),
      const SizedBox(height: 8),
      CopyButton('${shortUrl(code)}', label: 'Copy link', large: true),
    ],
  );
}

import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../constants/colors.dart';

class QrService {
  static final QrService _instance = QrService._internal();

  factory QrService() => _instance;

  QrService._internal();

  Future<ui.Image> generateQrImage({
    required String data,
    required double size,
    Color backgroundColor = Colors.white,
    Color foregroundColor = Colors.black,
  }) async {
    final painter = QrPainter(
      data: data,
      version: QrVersions.auto,
      color: foregroundColor,
      emptyColor: backgroundColor,
      gapless: true,
    );

    final picSize = size.toInt();
    final image = await painter.toImage(picSize as double);
    return image;
  }

  Widget buildQrCodeWidget({
    required String data,
    required double size,
    Color backgroundColor = Colors.white,
    Color foregroundColor = AppColors.primary,
    String? embeddedImagePath,
    double embeddedImageSize = 40.0,
  }) {
    return QrImageView(
      data: data,
      version: QrVersions.auto,
      size: size,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      padding: EdgeInsets.all(size * 0.1),
      embeddedImage:
          embeddedImagePath != null ? AssetImage(embeddedImagePath) : null,
      embeddedImageStyle:
          embeddedImagePath != null
              ? QrEmbeddedImageStyle(size: Size.square(embeddedImageSize))
              : null,
    );
  }

  Future<void> shareQrCode({
    required String data,
    required String title,
    double size = 300,
  }) async {
    try {
      final qrKey = GlobalKey();
      final qrWidget = RepaintBoundary(
        key: qrKey,
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              QrImageView(
                data: data,
                version: QrVersions.auto,
                size: size,
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: EdgeInsets.all(size * 0.1),
              ),
            ],
          ),
        ),
      );

      // Create a render object
      final repaintBoundary = RenderRepaintBoundary();

      // Create a BuildContext
      final BuildContext context = qrKey.currentContext!;

      // Get the render object from the context
      final RenderObject? renderObject = context.findRenderObject();

      // Capture the image
      final ui.Image image = await repaintBoundary.toImage(pixelRatio: 3.0);

      // Convert to bytes
      final byteData = (await image.toByteData(format: ui.ImageByteFormat.png));

      if (byteData != null) {
        // final Uint8List pngBytes = byteData.buffer.asUint8List();
        // Save to temporary file
        final tempDir = await getTemporaryDirectory();
        final file = await File('${tempDir.path}/qr_code.png').create();
        //await file.writeAsBytes(pngBytes as List<int>);

        // Share the file
        await Share.shareXFiles([
          XFile(file.path),
        ], text: 'Join my Mass group with this QR code');
      }
    } catch (e) {
      throw Exception('Failed to share QR code: $e');
    }
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../constants/app_icons.dart';
import '../theme/app_colors.dart';
import '../widgets/app_icon_button.dart';
import '../widgets/app_svg_icon.dart';
import '../widgets/adaptive/adaptive_scaffold.dart';

/// Reusable QR Scanner Page
/// Can be used for scanning wallet addresses, user IDs, etc.
class QrScannerPage extends StatefulWidget {
  final String title;
  final String? hint;
  final ValueChanged<String> onScanned;
  final bool Function(String)? validator;

  const QrScannerPage({
    super.key,
    this.title = 'Scan QR Code',
    this.hint,
    required this.onScanned,
    this.validator,
  });

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage>
    with SingleTickerProviderStateMixin {
  late MobileScannerController _controller;
  bool _isScanning = true;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture barcodeCapture) {
    if (!_isScanning) return;

    final barcode = barcodeCapture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    final value = barcode.rawValue!;

    // Validate if validator is provided
    if (widget.validator != null && !widget.validator!(value)) {
      return;
    }

    // Stop scanning and process result
    setState(() => _isScanning = false);

    // Call callback
    widget.onScanned(value);

    // Close scanner
    if (mounted) {
      context.pop();
    }
  }

  void _toggleFlash() {
    _controller.toggleTorch();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      title: widget.title,
      leading: AppIconButton(
        icon: const AppSvgIcon(iconName: AppIcons.arrowBack, size: 20),
        onPressed: () => context.pop(),
      ),
      actions: [
        AppIconButton(
          icon: const AppSvgIcon(iconName: AppIcons.flashOn, size: 20),
          onPressed: _toggleFlash,
        ),
      ],
      body: Stack(
        children: [
          // Camera view
          MobileScanner(
            controller: _controller,
            onDetect: _handleBarcode,
          ),

          // Overlay with transparent center
          CustomPaint(
            painter: _ScannerOverlayPainter(),
            child: const SizedBox.expand(),
          ),

          // Scanning animation
          if (_isScanning)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _ScanLinePainter(_animationController.value),
                  );
                },
              ),
            ),

          // Corner brackets
          Positioned.fill(
            child: CustomPaint(
              painter: _CornerBracketsPainter(),
            ),
          ),

          // Hint text
          if (widget.hint != null)
            Positioned(
              bottom: 100,
              left: 40,
              right: 40,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.hint!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Scanner overlay painter (dark overlay with transparent center)
class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.6);

    // Scanning area (centered square)
    final scanSize = size.width - 120;
    final scanRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: scanSize,
      height: scanSize,
    );

    // Create path with hole in center
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(scanRect, const Radius.circular(20)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Corner brackets painter
class _CornerBracketsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.solanaPurple
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final cornerSize = 30.0;

    // Calculate centered square scan area (same as overlay)
    final scanSize = size.width - 120;
    final scanRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: scanSize,
      height: scanSize,
    );

    final left = scanRect.left;
    final top = scanRect.top;
    final right = scanRect.right;
    final bottom = scanRect.bottom;

    // Top-left corner
    canvas.drawLine(Offset(left, top + cornerSize), Offset(left, top), paint);
    canvas.drawLine(Offset(left, top), Offset(left + cornerSize, top), paint);

    // Top-right corner
    canvas.drawLine(Offset(right - cornerSize, top), Offset(right, top), paint);
    canvas.drawLine(Offset(right, top), Offset(right, top + cornerSize), paint);

    // Bottom-left corner
    canvas.drawLine(Offset(left, bottom - cornerSize), Offset(left, bottom), paint);
    canvas.drawLine(Offset(left, bottom), Offset(left + cornerSize, bottom), paint);

    // Bottom-right corner
    canvas.drawLine(Offset(right - cornerSize, bottom), Offset(right, bottom), paint);
    canvas.drawLine(Offset(right, bottom), Offset(right, bottom - cornerSize), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Scan line painter (animated scanning line)
class _ScanLinePainter extends CustomPainter {
  final double position;

  _ScanLinePainter(this.position);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.solanaGreen.withValues(alpha: 0.8)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // Calculate centered square scan area (same as overlay)
    final scanSize = size.width - 120;
    final scanRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: scanSize,
      height: scanSize,
    );

    // Animate within the scan area bounds
    final y = scanRect.top + (scanRect.height * position);
    canvas.drawLine(
      Offset(scanRect.left, y),
      Offset(scanRect.right, y),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ScanLinePainter oldDelegate) => oldDelegate.position != position;
}

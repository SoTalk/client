import 'package:flutter/material.dart';

/// WhatsApp-style message bubble clipper with tail
class MessageBubbleClipper extends CustomClipper<Path> {
  final bool isMe;
  final bool showTail;
  final double radius;

  const MessageBubbleClipper({
    required this.isMe,
    required this.showTail,
    this.radius = 18.0,
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    final tightRadius = 6.0;
    final tailWidth = 8.0;
    final tailHeight = 10.0;

    if (showTail) {
      if (isMe) {
        // Right side bubble with tail on bottom-right
        path.moveTo(radius, 0);

        // Top edge
        path.lineTo(size.width - radius, 0);

        // Top-right corner
        path.arcToPoint(
          Offset(size.width, radius),
          radius: Radius.circular(radius),
        );

        // Right edge (until tail)
        path.lineTo(size.width, size.height - tailHeight - tightRadius);

        // Bottom-right corner before tail
        path.arcToPoint(
          Offset(size.width - tightRadius, size.height - tailHeight),
          radius: Radius.circular(tightRadius),
        );

        // Tail
        path.lineTo(size.width - tightRadius, size.height - tailHeight);

        // Curve out to tail point
        path.quadraticBezierTo(
          size.width - tailWidth / 2,
          size.height - tailHeight / 2,
          size.width - tailWidth,
          size.height,
        );

        // Curve back from tail
        path.quadraticBezierTo(
          size.width - tailWidth - 2,
          size.height - tailHeight / 3,
          size.width - tailWidth - tightRadius,
          size.height - tailHeight,
        );

        // Bottom edge
        path.lineTo(radius, size.height - tailHeight);

        // Continue bottom edge
        path.arcToPoint(
          Offset(0, size.height - tailHeight - radius),
          radius: Radius.circular(radius),
        );

        // Left edge
        path.lineTo(0, radius);

        // Top-left corner
        path.arcToPoint(
          Offset(radius, 0),
          radius: Radius.circular(radius),
        );
      } else {
        // Left side bubble with tail on bottom-left
        path.moveTo(radius, 0);

        // Top edge
        path.lineTo(size.width - radius, 0);

        // Top-right corner
        path.arcToPoint(
          Offset(size.width, radius),
          radius: Radius.circular(radius),
        );

        // Right edge
        path.lineTo(size.width, size.height - tailHeight - radius);

        // Bottom-right corner
        path.arcToPoint(
          Offset(size.width - radius, size.height - tailHeight),
          radius: Radius.circular(radius),
        );

        // Bottom edge (until tail)
        path.lineTo(tailWidth + tightRadius, size.height - tailHeight);

        // Curve to tail
        path.quadraticBezierTo(
          tailWidth + 2,
          size.height - tailHeight / 3,
          tailWidth,
          size.height,
        );

        // Curve back from tail point
        path.quadraticBezierTo(
          tailWidth / 2,
          size.height - tailHeight / 2,
          tightRadius,
          size.height - tailHeight,
        );

        // Bottom-left corner after tail
        path.arcToPoint(
          Offset(0, size.height - tailHeight - tightRadius),
          radius: Radius.circular(tightRadius),
        );

        // Left edge
        path.lineTo(0, radius);

        // Top-left corner
        path.arcToPoint(
          Offset(radius, 0),
          radius: Radius.circular(radius),
        );
      }
    } else {
      // No tail - standard rounded rectangle
      if (isMe) {
        // Right side bubble without tail
        path.moveTo(radius, 0);
        path.lineTo(size.width - radius, 0);
        path.arcToPoint(
          Offset(size.width, radius),
          radius: Radius.circular(radius),
        );
        path.lineTo(size.width, size.height - tightRadius);
        path.arcToPoint(
          Offset(size.width - tightRadius, size.height),
          radius: Radius.circular(tightRadius),
        );
        path.lineTo(radius, size.height);
        path.arcToPoint(
          Offset(0, size.height - radius),
          radius: Radius.circular(radius),
        );
        path.lineTo(0, radius);
        path.arcToPoint(
          Offset(radius, 0),
          radius: Radius.circular(radius),
        );
      } else {
        // Left side bubble without tail
        path.moveTo(radius, 0);
        path.lineTo(size.width - radius, 0);
        path.arcToPoint(
          Offset(size.width, radius),
          radius: Radius.circular(radius),
        );
        path.lineTo(size.width, size.height - radius);
        path.arcToPoint(
          Offset(size.width - radius, size.height),
          radius: Radius.circular(radius),
        );
        path.lineTo(tightRadius, size.height);
        path.arcToPoint(
          Offset(0, size.height - tightRadius),
          radius: Radius.circular(tightRadius),
        );
        path.lineTo(0, radius);
        path.arcToPoint(
          Offset(radius, 0),
          radius: Radius.circular(radius),
        );
      }
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(MessageBubbleClipper oldClipper) {
    return oldClipper.isMe != isMe ||
        oldClipper.showTail != showTail ||
        oldClipper.radius != radius;
  }
}

/// Custom painter for bubble shadow
class MessageBubbleShadowPainter extends CustomPainter {
  final bool isMe;
  final bool showTail;
  final Color shadowColor;
  final double radius;
  final double blurRadius;

  const MessageBubbleShadowPainter({
    required this.isMe,
    required this.showTail,
    required this.shadowColor,
    this.radius = 18.0,
    this.blurRadius = 8.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = MessageBubbleClipper(
      isMe: isMe,
      showTail: showTail,
      radius: radius,
    ).getClip(size);

    canvas.drawPath(
      path,
      Paint()
        ..color = shadowColor
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurRadius),
    );
  }

  @override
  bool shouldRepaint(MessageBubbleShadowPainter oldDelegate) {
    return oldDelegate.isMe != isMe ||
        oldDelegate.showTail != showTail ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.radius != radius ||
        oldDelegate.blurRadius != blurRadius;
  }
}

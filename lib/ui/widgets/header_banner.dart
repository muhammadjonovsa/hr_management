import 'package:flutter/material.dart';
import '../core/design_system.dart';

class HeaderBanner extends StatelessWidget {
  final VoidCallback? onTap;

  const HeaderBanner({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: AppDesign.bannerHeight,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: ClipRRect(
          child: Image.asset(
            'assets/banner.png',
            width: double.infinity,
            height: AppDesign.bannerHeight,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: AppDesign.bannerHeight,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFECA322), Color(0xFFD63124), Color(0xFF1995AD)],
                    stops: [0.2, 0.5, 0.9],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _AbstractShapesPainter()),
                    ),
                    const Center(
                      child: Icon(Icons.people_alt, size: 80, color: Colors.white54),
                    ),
                    const Positioned(
                      bottom: 3,
                      right: 20,
                      child: Text(
                        'Banner rasmini "assets/banner.png" ga joylang',
                        style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AbstractShapesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    paint.color = Colors.white.withValues(alpha: 0.1);
    var path = Path();
    path.moveTo(0, size.height * 0.5);
    path.lineTo(size.width * 0.3, size.height * 0.5);
    path.lineTo(size.width * 0.4, size.height * 0.2);
    path.lineTo(size.width, size.height * 0.2);
    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    canvas.drawPath(path, paint);

    paint.color = Colors.black.withValues(alpha: 0.1);
    var path2 = Path();
    path2.moveTo(size.width * 0.2, size.height);
    path2.lineTo(size.width * 0.3, size.height * 0.6);
    path2.lineTo(size.width * 0.6, size.height * 0.6);
    path2.lineTo(size.width * 0.7, size.height);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

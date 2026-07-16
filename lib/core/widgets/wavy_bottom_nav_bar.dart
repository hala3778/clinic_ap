import 'package:clinic_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class WavyBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<WavyNavItem> items;

  const WavyBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _WaveClipper(),
              child: Container(
                height: 70,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 70,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(items.length, (index) {
                  final isSelected = index == currentIndex;
                  return GestureDetector(
                    onTap: () => onTap(index),
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      width: 72,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryBlue.withValues(alpha: 0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              items[index].icon,
                              size: 24,
                              color: isSelected ? AppColors.primaryBlue : AppColors.textGrey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[index].label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? AppColors.primaryBlue : AppColors.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: const Size(double.infinity, 30),
              painter: _WaveShadowPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class WavyNavItem {
  final IconData icon;
  final String label;
  const WavyNavItem({required this.icon, required this.label});
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;

    path.moveTo(0, 20);
    path.quadraticBezierTo(w * 0.15, 0, w * 0.3, 12);
    path.quadraticBezierTo(w * 0.42, 20, w * 0.5, 8);
    path.quadraticBezierTo(w * 0.58, 20, w * 0.7, 12);
    path.quadraticBezierTo(w * 0.85, 0, w, 20);
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _WaveShadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.06)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final path = Path();
    path.moveTo(0, 20);
    path.quadraticBezierTo(size.width * 0.15, 0, size.width * 0.3, 12);
    path.quadraticBezierTo(size.width * 0.42, 20, size.width * 0.5, 8);
    path.quadraticBezierTo(size.width * 0.58, 20, size.width * 0.7, 12);
    path.quadraticBezierTo(size.width * 0.85, 0, size.width, 20);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

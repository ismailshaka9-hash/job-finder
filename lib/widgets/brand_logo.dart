import 'package:flutter/material.dart';

import '../core/theme.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  const BrandLogo({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(size * .28),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.work_outline_rounded,
                color: Colors.white,
                size: size * .52,
              ),
              Positioned(
                right: size * .08,
                top: size * .08,
                child: Container(
                  width: size * .18,
                  height: size * .18,
                  decoration: const BoxDecoration(
                    color: Color(0xFF63D8B5),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: size * .18),
        Text(
          'ShaqoHel',
          style: TextStyle(
            fontSize: size * .48,
            fontWeight: FontWeight.w900,
            color: AppTheme.text,
            letterSpacing: -.8,
          ),
        ),
      ],
    );
  }
}

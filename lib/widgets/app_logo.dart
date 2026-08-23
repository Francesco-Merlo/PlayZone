import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool animated;

  const AppLogo({super.key, this.size = 60, this.animated = false});

  @override
  Widget build(BuildContext context) {
    // Tengo il logo in un widget separato perché verrà usato
    // sia nella pagina di accesso sia nella barra della Home.
    final logo = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.25),
            blurRadius: size * 0.35,
            spreadRadius: -size * 0.1,
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/playzone_logo.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );

    if (!animated) {
      return logo;
    }

    // L'animazione viene eseguita solo quando il widget appare.
    // In questo modo il logo è più vivo senza continuare a muoversi.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: logo,
    );
  }
}

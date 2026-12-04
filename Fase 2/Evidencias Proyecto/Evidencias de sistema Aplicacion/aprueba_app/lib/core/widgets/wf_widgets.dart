import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../theme/wf_colors.dart';

/// Barra de progreso del wireframe (redondeada).
class WfBar extends StatelessWidget {
  const WfBar({super.key, required this.value, this.color, this.height = 8});

  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = WfColors.of(context);
    final v = value.clamp(0.0, 1.0).toDouble();

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: c.line,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: v,
          child: Container(
            decoration: BoxDecoration(
              color: color ?? c.brand,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ),
    );
  }
}

/// Etiqueta pequeña (tag) del wireframe.
class WfTag extends StatelessWidget {
  const WfTag({super.key, required this.text, this.bg, this.fg});

  final String text;
  final Color? bg;
  final Color? fg;

  @override
  Widget build(BuildContext context) {
    final c = WfColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg ?? c.chip,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: WfColors.readableForeground(
            fg ?? c.muted,
            Color.alphaBlend(bg ?? c.chip, c.bg),
          ),
        ),
      ),
    );
  }
}

/// Moneda de medalla como en el wireframe.
class MedalCoin extends StatelessWidget {
  const MedalCoin({super.key, required this.tier, this.size = 28});

  final String tier;
  final double size;

  static const _color = {
    'bronze': AppColors.bronze,
    'silver': AppColors.silver,
    'gold': AppColors.gold,
    'diamond': AppColors.diamond,
    'platinum': AppColors.platinum,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _color[tier] ?? AppColors.bronze,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomPaint(size: Size.square(size * .56), painter: _MedalMark(
        gem: tier == 'diamond' || tier == 'platinum',
        color: tier == 'gold' ? AppColors.azul : Colors.white,
      )),
    );
  }
}

class _MedalMark extends CustomPainter {
  const _MedalMark({required this.gem, required this.color});
  final bool gem;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final ink = Paint()..color = color..style = PaintingStyle.stroke
      ..strokeWidth = 2..strokeJoin = StrokeJoin.round;
    if (gem) {
      canvas.drawPath(Path()..moveTo(2,9)..lineTo(6,3)..lineTo(18,3)..lineTo(22,9)..lineTo(12,21)..close(), ink);
      canvas.drawLine(const Offset(2,9), const Offset(22,9), ink);
    } else {
      canvas.drawPath(Path()..moveTo(4,2)..lineTo(9,2)..lineTo(13,8)..moveTo(20,2)..lineTo(15,2)..lineTo(11,8), ink);
      canvas.drawCircle(const Offset(12,15), 7, ink);
    }
  }
  @override
  bool shouldRepaint(_MedalMark old) => old.gem != gem || old.color != color;
}

/// Logo oficial (assets/images/logo.png). Si el archivo falta, muestra el nombre.
class WfLogo extends StatelessWidget {
  const WfLogo({super.key, this.height = 140});

  final double height;

  @override
  Widget build(BuildContext context) {
    final c = WfColors.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        'assets/images/logo.png',
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stack) => SizedBox(
          height: height,
          child: Center(
            child: Text(
              'Aprueba',
              style: GoogleFonts.montserrat(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: c.brand,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pantalla provisoria para los módulos que aún no están armados.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, required this.emoji});

  final String title;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final c = WfColors.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Próximamente',
                style: GoogleFonts.inter(fontSize: 13, color: c.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

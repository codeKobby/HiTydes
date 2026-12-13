import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

enum AppEmptyStateIllustrationKind {
  calendar,
  tasks,
  goals,
  systems,
  notifications,
  inbox,
  profile,
}

class AppEmptyStateIllustration extends StatelessWidget {
  const AppEmptyStateIllustration({required this.kind, super.key});

  final AppEmptyStateIllustrationKind kind;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 176,
      height: 152,
      child: CustomPaint(painter: _EmptyStateIllustrationPainter(kind)),
    );
  }
}

class _EmptyStateIllustrationPainter extends CustomPainter {
  const _EmptyStateIllustrationPainter(this.kind);

  final AppEmptyStateIllustrationKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final halo = Offset(size.width * 0.43, size.height * 0.43);
    canvas.drawCircle(halo, 54, Paint()..color = AppColors.primarySubtle);
    _paintSparkle(canvas, Offset(size.width * 0.8, size.height * 0.2), 7);
    canvas.drawCircle(
      Offset(size.width * 0.17, size.height * 0.76),
      3,
      Paint()..color = AppColors.secondary,
    );

    switch (kind) {
      case AppEmptyStateIllustrationKind.calendar:
        _paintCalendar(canvas);
      case AppEmptyStateIllustrationKind.tasks:
        _paintTasks(canvas);
      case AppEmptyStateIllustrationKind.goals:
        _paintGoals(canvas);
      case AppEmptyStateIllustrationKind.systems:
        _paintSystems(canvas);
      case AppEmptyStateIllustrationKind.notifications:
        _paintNotifications(canvas);
      case AppEmptyStateIllustrationKind.inbox:
        _paintInbox(canvas);
      case AppEmptyStateIllustrationKind.profile:
        _paintProfile(canvas);
    }
  }

  void _paintCalendar(Canvas canvas) {
    _drawCard(canvas, const Rect.fromLTWH(47, 28, 71, 88));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(49, 30, 67, 26),
        const Radius.circular(8),
      ),
      Paint()..color = AppColors.primarySubtle,
    );
    _drawLine(
      canvas,
      const Offset(49, 57),
      const Offset(116, 57),
      AppColors.border,
    );
    for (final x in [64.0, 101.0]) {
      _drawLine(
        canvas,
        Offset(x, 25),
        Offset(x, 39),
        AppColors.primary,
        width: 3,
      );
    }

    const dates = [
      Offset(64, 69),
      Offset(82, 69),
      Offset(100, 69),
      Offset(64, 86),
      Offset(82, 86),
      Offset(100, 86),
      Offset(64, 103),
      Offset(82, 103),
      Offset(100, 103),
    ];
    for (final date in dates) {
      final selected = date == const Offset(82, 86);
      canvas.drawCircle(
        date,
        selected ? 6 : 3,
        Paint()..color = selected ? AppColors.primary : AppColors.secondary,
      );
      if (selected) {
        canvas.drawCircle(date, 1.5, Paint()..color = AppColors.surface);
      }
    }
    _drawCard(canvas, const Rect.fromLTWH(99, 91, 37, 26), radius: 7);
    canvas.drawCircle(
      const Offset(108, 104),
      3,
      Paint()..color = AppColors.secondary,
    );
    _drawLine(
      canvas,
      const Offset(115, 104),
      const Offset(129, 104),
      AppColors.primary,
      width: 2,
    );
  }

  void _paintTasks(Canvas canvas) {
    _drawCard(canvas, const Rect.fromLTWH(47, 28, 71, 89));
    for (var index = 0; index < 3; index++) {
      final y = 51.0 + index * 21;
      if (index == 0) {
        canvas.drawCircle(Offset(61, y), 6, Paint()..color = AppColors.primary);
        _drawCheck(canvas, Offset(61, y), 5, AppColors.surface);
      } else {
        canvas.drawCircle(
          Offset(61, y),
          5.5,
          Paint()
            ..color = AppColors.secondary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      _drawLine(
        canvas,
        Offset(74, y),
        Offset(index == 1 ? 104 : 107, y),
        index == 2 ? AppColors.border : AppColors.secondary,
        width: 3,
      );
    }

    final badge = Path()
      ..addOval(Rect.fromCircle(center: const Offset(121, 101), radius: 19));
    canvas.drawShadow(badge, AppColors.shadow, 7, true);
    canvas.drawPath(badge, Paint()..color = AppColors.surface);
    canvas.drawPath(
      badge,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _drawCheck(canvas, const Offset(121, 101), 9, AppColors.primary);
  }

  void _paintGoals(Canvas canvas) {
    final hill = Path()
      ..moveTo(28, 116)
      ..quadraticBezierTo(52, 78, 78, 99)
      ..quadraticBezierTo(104, 67, 139, 111)
      ..lineTo(139, 124)
      ..lineTo(28, 124)
      ..close();
    canvas.drawShadow(hill, AppColors.shadow, 5, true);
    canvas.drawPath(hill, Paint()..color = AppColors.surface);
    canvas.drawPath(
      hill,
      Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    _drawLine(
      canvas,
      const Offset(82, 103),
      const Offset(82, 39),
      AppColors.primary,
      width: 3.5,
    );
    final flag = Path()
      ..moveTo(84, 42)
      ..lineTo(116, 47)
      ..lineTo(101, 59)
      ..lineTo(84, 55)
      ..close();
    canvas.drawPath(flag, Paint()..color = AppColors.secondary);
    canvas.drawPath(
      flag,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      const Offset(54, 105),
      5,
      Paint()..color = AppColors.primarySubtle,
    );
    canvas.drawCircle(
      const Offset(54, 105),
      2,
      Paint()..color = AppColors.primary,
    );
  }

  void _paintSystems(Canvas canvas) {
    final links = Path()
      ..moveTo(56, 60)
      ..quadraticBezierTo(72, 42, 92, 50)
      ..quadraticBezierTo(123, 58, 117, 83)
      ..quadraticBezierTo(111, 111, 82, 101)
      ..quadraticBezierTo(60, 91, 56, 60);
    canvas.drawPath(
      links,
      Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    _drawNode(canvas, const Offset(56, 60), 12, AppColors.surface);
    _drawNode(canvas, const Offset(92, 50), 16, AppColors.primary);
    _drawNode(canvas, const Offset(117, 83), 12, AppColors.surface);
    _drawNode(canvas, const Offset(82, 101), 14, AppColors.secondary);
    canvas.drawCircle(
      const Offset(92, 50),
      4,
      Paint()..color = AppColors.surface,
    );
    canvas.drawCircle(
      const Offset(82, 101),
      4,
      Paint()..color = AppColors.surface,
    );
    _paintSparkle(canvas, const Offset(128, 46), 5);
  }

  void _paintNotifications(Canvas canvas) {
    _drawCard(canvas, const Rect.fromLTWH(53, 31, 65, 75), radius: 9);
    _drawCard(canvas, const Rect.fromLTWH(43, 40, 69, 77), radius: 9);
    _drawLine(
      canvas,
      const Offset(55, 55),
      const Offset(101, 55),
      AppColors.primary,
      width: 2.5,
    );
    for (var index = 0; index < 3; index++) {
      final y = 69.0 + index * 15;
      canvas.drawCircle(
        Offset(56, y),
        3,
        Paint()
          ..color = index == 0 ? AppColors.secondary : AppColors.primarySubtle,
      );
      _drawLine(
        canvas,
        Offset(65, y),
        Offset(index == 2 ? 84 : 96, y),
        index == 2 ? AppColors.border : AppColors.secondary,
        width: 2.5,
      );
    }
    canvas.drawCircle(
      const Offset(111, 43),
      8,
      Paint()..color = AppColors.primary,
    );
    canvas.drawCircle(
      const Offset(111, 43),
      2.5,
      Paint()..color = AppColors.surface,
    );
  }

  void _paintInbox(Canvas canvas) {
    _drawCard(canvas, const Rect.fromLTWH(59, 31, 53, 63), radius: 7);
    _drawLine(
      canvas,
      const Offset(69, 48),
      const Offset(101, 48),
      AppColors.secondary,
      width: 2.5,
    );
    _drawLine(
      canvas,
      const Offset(69, 59),
      const Offset(96, 59),
      AppColors.border,
      width: 2.5,
    );

    final tray = Path()
      ..moveTo(40, 77)
      ..lineTo(54, 105)
      ..quadraticBezierTo(85, 117, 116, 105)
      ..lineTo(132, 77)
      ..lineTo(104, 88)
      ..lineTo(91, 78)
      ..lineTo(78, 88)
      ..close();
    canvas.drawShadow(tray, AppColors.shadow, 6, true);
    canvas.drawPath(tray, Paint()..color = AppColors.surface);
    canvas.drawPath(
      tray,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(
      const Offset(106, 76),
      5,
      Paint()..color = AppColors.secondary,
    );
  }

  void _paintProfile(Canvas canvas) {
    _drawCard(canvas, const Rect.fromLTWH(40, 34, 94, 77), radius: 10);
    canvas.drawCircle(
      const Offset(66, 70),
      20,
      Paint()..color = AppColors.primarySubtle,
    );
    canvas.drawCircle(
      const Offset(66, 63),
      7,
      Paint()..color = AppColors.secondary,
    );
    final shoulders = Path()
      ..moveTo(51, 88)
      ..quadraticBezierTo(53, 74, 66, 74)
      ..quadraticBezierTo(79, 74, 81, 88)
      ..close();
    canvas.drawPath(shoulders, Paint()..color = AppColors.primary);

    _drawLine(
      canvas,
      const Offset(94, 58),
      const Offset(121, 58),
      AppColors.primary,
      width: 3,
    );
    _drawLine(
      canvas,
      const Offset(94, 72),
      const Offset(116, 72),
      AppColors.secondary,
      width: 2.5,
    );
    _drawLine(
      canvas,
      const Offset(94, 85),
      const Offset(122, 85),
      AppColors.border,
      width: 2.5,
    );
    canvas.drawCircle(
      const Offset(126, 101),
      10,
      Paint()..color = AppColors.secondary,
    );
    canvas.drawCircle(
      const Offset(126, 101),
      3,
      Paint()..color = AppColors.surface,
    );
  }

  void _drawCard(Canvas canvas, Rect rect, {double radius = 10}) {
    final rounded = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final path = Path()..addRRect(rounded);
    canvas.drawShadow(path, AppColors.shadow, 7, true);
    canvas.drawRRect(rounded, Paint()..color = AppColors.surface);
    canvas.drawRRect(
      rounded,
      Paint()
        ..color = AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color, {
    double width = 2,
  }) {
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawCheck(Canvas canvas, Offset center, double size, Color color) {
    final check = Path()
      ..moveTo(center.dx - size * 0.55, center.dy)
      ..lineTo(center.dx - size * 0.1, center.dy + size * 0.45)
      ..lineTo(center.dx + size * 0.6, center.dy - size * 0.45);
    canvas.drawPath(
      check,
      Paint()
        ..color = color
        ..strokeWidth = 2.3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawNode(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(center, radius, Paint()..color = color);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _paintSparkle(Canvas canvas, Offset center, double radius) {
    final sparkle = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + 1,
        center.dy - 1,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + 1,
        center.dy + 1,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - 1,
        center.dy + 1,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - 1,
        center.dy - 1,
        center.dx,
        center.dy - radius,
      )
      ..close();
    canvas.drawPath(sparkle, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(covariant _EmptyStateIllustrationPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

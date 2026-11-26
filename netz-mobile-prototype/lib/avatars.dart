import 'package:flutter/material.dart';

const avatarNames = ['Arjun', 'Dev', 'Kabir', 'Maya', 'Tara', 'Riya'];

/// Six original, resolution-independent flat portraits. No gender is inferred
/// or stored from the user's choice of illustration.
class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar(this.index, {super.key, this.size = 72});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) => ClipOval(
    child: CustomPaint(
      size: Size.square(size),
      painter: CharacterPainter(index),
    ),
  );
}

class CharacterPainter extends CustomPainter {
  const CharacterPainter(this.index);
  final int index;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 100, size.height / 100);
    final bg = [
      0xffe1eaff,
      0xffe3f5ed,
      0xffffeadb,
      0xffefe5ff,
      0xffffe5ec,
      0xffdef3fc,
    ][index];
    final skin = Color(
      [
        0xffbf825c,
        0xffe4b08b,
        0xff8f573f,
        0xffdba078,
        0xffa66a48,
        0xffeac29d,
      ][index],
    );
    final shirt = Color(
      [
        0xff395cff,
        0xff137d79,
        0xff6343cc,
        0xff8250e8,
        0xffda5388,
        0xff2468d5,
      ][index],
    );
    const hair = Color(0xff20233c);
    void oval(Rect r, Color color) => c.drawOval(r, Paint()..color = color);
    void path(Path p, Color color) => c.drawPath(p, Paint()..color = color);
    void line(Offset a, Offset b, Color color, double width) => c.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
    c.drawColor(Color(bg), BlendMode.src);
    oval(
      const Rect.fromLTWH(70, 11, 18, 18),
      Colors.white.withValues(alpha: .5),
    );
    oval(
      const Rect.fromLTWH(9, 57, 12, 12),
      Colors.white.withValues(alpha: .45),
    );
    if (index >= 3) {
      oval(const Rect.fromLTWH(24, 15, 52, 66), hair);
      if (index == 3) oval(const Rect.fromLTWH(66, 35, 21, 39), hair);
      if (index == 4) oval(const Rect.fromLTWH(38, 5, 24, 24), hair);
    }
    path(
      Path()
        ..moveTo(11, 100)
        ..cubicTo(12, 75, 28, 70, 42, 69)
        ..lineTo(58, 69)
        ..cubicTo(79, 72, 89, 81, 91, 100)
        ..close(),
      shirt,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(42, 57, 16, 20),
        const Radius.circular(7),
      ),
      Paint()..color = skin,
    );
    oval(const Rect.fromLTWH(41, 61, 18, 8), const Color(0x22733924));
    oval(const Rect.fromLTWH(27, 38, 11, 17), skin);
    oval(const Rect.fromLTWH(63, 38, 11, 17), skin);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(32, 23, 36, 43),
        const Radius.circular(17),
      ),
      Paint()..color = skin,
    );
    if (index == 0) {
      path(
        Path()
          ..moveTo(30, 42)
          ..lineTo(28, 25)
          ..quadraticBezierTo(33, 9, 53, 16)
          ..quadraticBezierTo(72, 10, 71, 28)
          ..lineTo(67, 42)
          ..lineTo(62, 28)
          ..quadraticBezierTo(44, 36, 35, 29)
          ..close(),
        hair,
      );
    } else if (index == 1) {
      for (final p in [
        const Offset(33, 25),
        const Offset(39, 18),
        const Offset(49, 17),
        const Offset(60, 19),
        const Offset(67, 27),
      ]) {
        c.drawCircle(p, 9, Paint()..color = hair);
      }
      line(const Offset(32, 31), const Offset(33, 41), hair, 5);
      line(const Offset(67, 31), const Offset(67, 41), hair, 5);
    } else if (index == 2) {
      path(
        Path()
          ..moveTo(30, 38)
          ..lineTo(31, 24)
          ..quadraticBezierTo(50, 4, 69, 24)
          ..lineTo(70, 40)
          ..lineTo(63, 30)
          ..lineTo(35, 31)
          ..close(),
        hair,
      );
      path(
        Path()
          ..moveTo(34, 53)
          ..quadraticBezierTo(49, 67, 66, 53)
          ..quadraticBezierTo(64, 70, 50, 71)
          ..quadraticBezierTo(37, 68, 34, 53),
        hair,
      );
    } else {
      path(
        Path()
          ..moveTo(30, 45)
          ..lineTo(29, 29)
          ..quadraticBezierTo(48, 5, 70, 27)
          ..lineTo(70, 48)
          ..quadraticBezierTo(60, 43, 56, 26)
          ..quadraticBezierTo(42, 37, 32, 36)
          ..close(),
        hair,
      );
      if (index == 5) {
        path(
          Path()
            ..moveTo(66, 33)
            ..quadraticBezierTo(80, 48, 71, 68)
            ..lineTo(64, 72)
            ..lineTo(65, 43)
            ..close(),
          hair,
        );
      }
      c.drawCircle(
        const Offset(30, 53),
        2,
        Paint()..color = const Color(0xfff0b957),
      );
      c.drawCircle(
        const Offset(70, 53),
        2,
        Paint()..color = const Color(0xfff0b957),
      );
    }
    line(const Offset(39, 39), const Offset(45, 38), hair, 1.7);
    line(const Offset(56, 38), const Offset(62, 39), hair, 1.7);
    oval(const Rect.fromLTWH(40, 43, 3, 4), hair);
    oval(const Rect.fromLTWH(57, 43, 3, 4), hair);
    c.drawPath(
      Path()
        ..moveTo(50, 46)
        ..lineTo(48, 51)
        ..lineTo(51, 51),
      Paint()
        ..color = const Color(0xff9e6249)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    c.drawPath(
      Path()
        ..moveTo(43, 55)
        ..quadraticBezierTo(50, 61, 58, 55),
      Paint()
        ..color = const Color(0xff713d36)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    if (index == 1) {
      for (final x in [36.0, 53.0]) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 40, 12, 10),
            const Radius.circular(4),
          ),
          Paint()
            ..color = hair
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      line(const Offset(48, 44), const Offset(53, 44), hair, 1.5);
    }
    c.drawPath(
      Path()
        ..moveTo(38, 72)
        ..quadraticBezierTo(50, 86, 62, 72),
      Paint()
        ..color = Colors.white.withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    line(
      const Offset(26, 86),
      const Offset(24, 99),
      Colors.white.withValues(alpha: .35),
      2,
    );
    line(
      const Offset(74, 86),
      const Offset(76, 99),
      Colors.white.withValues(alpha: .35),
      2,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(63, 86, 9, 4),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white.withValues(alpha: .85),
    );
  }

  @override
  bool shouldRepaint(CharacterPainter oldDelegate) =>
      oldDelegate.index != index;
}

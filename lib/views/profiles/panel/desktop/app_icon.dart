import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/typography.dart';

/// The art of a desktop app's icon.
enum PanelIconArt {
  status,
  activity,
  lines,
  visitors,
  exits,
  rules,
  reach,
  attacks,
  store,
  audit,
  logs,
  settings,
  account,
  terminal,
  nginx,
  caddy,
  docker,
  vnstat,
  iperf3,
  htop,
  fail2ban,
  claude,
  hermes,
  chatgpt,
  openclaw,
}

/// The art for a piece of server software the panel's catalog lists, by its
/// catalog id; null when it has none of its own.
PanelIconArt? panelSoftwareArt(String id) => switch (id) {
  'nginx' => PanelIconArt.nginx,
  'caddy' => PanelIconArt.caddy,
  'docker' => PanelIconArt.docker,
  'vnstat' => PanelIconArt.vnstat,
  'iperf3' => PanelIconArt.iperf3,
  'htop' => PanelIconArt.htop,
  'fail2ban' => PanelIconArt.fail2ban,
  'claude-code' => PanelIconArt.claude,
  'hermes-agent' => PanelIconArt.hermes,
  'codex' => PanelIconArt.chatgpt,
  'openclaw' => PanelIconArt.openclaw,
  _ => null,
};

/// A macOS app icon filling a [size]-sided square: the art on a squircle plate
/// with depth, inside the margin macOS keeps for the drop shadow.
class PanelAppIcon extends StatelessWidget {
  const PanelAppIcon({super.key, this.art, this.monogram = '', this.size = 64});

  /// Null draws a neutral plate with [monogram]'s first letter.
  final PanelIconArt? art;
  final String monogram;
  final double size;

  static final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

  @override
  Widget build(BuildContext context) {
    final letter = art == null
        ? _letter.firstMatch(monogram)?.group(0)?.toUpperCase() ?? ''
        : '';
    final picture = _pictures[art];
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          isComplex: true,
          painter: _IconPainter(
            art: art,
            letter: letter,
            letterStyle: letter.isEmpty
                ? null
                : AppTextStyle.custom(
                    context,
                    size: size * 0.46,
                    leading: size * 0.5,
                    weight: FontWeight.w600,
                  ).copyWith(
                    color: _white,
                    shadows: [
                      Shadow(
                        color: const Color(0x33000000),
                        offset: Offset(0, size * 0.012),
                      ),
                    ],
                  ),
          ),
          child: picture == null
              ? null
              : _PlatePicture(asset: picture, size: size),
        ),
      ),
    );
  }
}

class _PlatePicture extends StatelessWidget {
  const _PlatePicture({required this.asset, required this.size});

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    final unit = size / _grid;
    return Padding(
      padding: EdgeInsets.all(_plate.left * unit),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.all(_corner * unit),
        child: Image.asset(asset, fit: BoxFit.fill, excludeFromSemantics: true),
      ),
    );
  }
}

const _grid = 1024.0;
const _plate = Rect.fromLTRB(100, 100, 924, 924);
const _corner = Radius.circular(185.4);
const _middle = Offset(512, 512);

// Below this side a 1024 grid unit is under a fiftieth of a dp, so the art
// drops its hairlines and thickens what is left.
const _compactSide = 32.0;

const _white = Color(0xFFFFFFFF);
const _paper = Color(0xFFE6E9F0);

const _glyphShadow = [(8.0, 0.55), (18.0, 0.35)];

final _dropShadow = Paint()
  ..color = const Color(0x4D000000)
  ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);

final _bevel = Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = 14
  ..shader = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x8CFFFFFF),
      Color(0x00FFFFFF),
      Color(0x00000000),
      Color(0x2E000000),
    ],
    stops: [0, 0.24, 0.72, 1],
  ).createShader(_plate);

class _IconPainter extends CustomPainter {
  const _IconPainter({
    required this.art,
    required this.letter,
    required this.letterStyle,
  });

  final PanelIconArt? art;
  final String letter;
  final TextStyle? letterStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final art = this.art;
    final drawing = art == null
        ? _monogram
        : _drawingOf(art, compact: side < _compactSide);
    final plate = RSuperellipse.fromRectAndRadius(_plate, _corner);
    canvas
      ..save()
      ..translate((size.width - side) / 2, (size.height - side) / 2)
      ..scale(side / _grid)
      ..drawRSuperellipse(
        RSuperellipse.fromRectAndRadius(
          _plate.shift(const Offset(0, 12)),
          _corner,
        ),
        _dropShadow,
      )
      ..drawRSuperellipse(
        plate,
        Paint()..shader = _vertical(drawing.top, drawing.bottom),
      )
      ..clipRSuperellipse(plate);
    drawing.paint(canvas);
    canvas
      ..drawRSuperellipse(plate, _bevel)
      ..restore();
    if (letter.isNotEmpty) {
      _paintLetter(canvas, size);
    }
  }

  void _paintLetter(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: TextSpan(text: letter, style: letterStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        (size.width - painter.width) / 2,
        (size.height - painter.height) / 2,
      ),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(_IconPainter oldDelegate) =>
      oldDelegate.art != art ||
      oldDelegate.letter != letter ||
      oldDelegate.letterStyle != letterStyle;
}

final class _Mark {
  _Mark(this.path, this.paint, {this.casts = true});

  final Path path;
  final Paint paint;
  final bool casts;
}

final class _Drawing {
  const _Drawing(this.top, this.bottom, this.marks, {this.lift = 0.22});

  final Color top;
  final Color bottom;
  final List<_Mark> marks;

  /// The opacity of the shadow the glyph drops on the plate.
  final double lift;

  void paint(Canvas canvas) {
    if (lift > 0) {
      for (final (drop, share) in _glyphShadow) {
        final shadow = Color.fromRGBO(0, 0, 0, lift * share);
        canvas
          ..save()
          ..translate(0, drop);
        for (final mark in marks) {
          if (mark.casts) {
            canvas.drawPath(
              mark.path,
              Paint()
                ..style = mark.paint.style
                ..strokeWidth = mark.paint.strokeWidth
                ..strokeCap = mark.paint.strokeCap
                ..strokeJoin = mark.paint.strokeJoin
                ..color = shadow,
            );
          }
        }
        canvas.restore();
      }
    }
    for (final mark in marks) {
      canvas.drawPath(mark.path, mark.paint);
    }
  }
}

const _monogram = _Drawing(Color(0xFFA7A7AF), Color(0xFF66666E), []);
const _whitePlate = _Drawing(_white, Color(0xFFEEF0F4), []);

/// Art taken from the maker's own icon where no drawing of ours would pass
/// for it, laid over the whole plate as that icon lays it.
const _pictures = {PanelIconArt.hermes: 'assets/images/apps/hermes_agent.png'};

final _drawings = <(PanelIconArt, bool), _Drawing>{};

_Drawing _drawingOf(PanelIconArt art, {required bool compact}) =>
    _drawings[(art, compact)] ??= switch (art) {
      PanelIconArt.status => _status(compact),
      PanelIconArt.activity => _activity(compact),
      PanelIconArt.lines => _lines(compact),
      PanelIconArt.visitors => _visitors(compact),
      PanelIconArt.exits => _exits(compact),
      PanelIconArt.rules => _rules(compact),
      PanelIconArt.reach => _reach(compact),
      PanelIconArt.attacks => _attacks(compact),
      PanelIconArt.store => _store(compact),
      PanelIconArt.audit => _audit(compact),
      PanelIconArt.logs => _logs(compact),
      PanelIconArt.settings => _settings(compact),
      PanelIconArt.account => _account(compact),
      PanelIconArt.terminal => _terminal(compact),
      PanelIconArt.nginx => _nginx(compact),
      PanelIconArt.caddy => _caddy(compact),
      PanelIconArt.docker => _docker(compact),
      PanelIconArt.vnstat => _vnstat(compact),
      PanelIconArt.iperf3 => _iperf3(compact),
      PanelIconArt.htop => _htop(compact),
      PanelIconArt.fail2ban => _fail2ban(compact),
      PanelIconArt.claude => _claude(compact),
      PanelIconArt.hermes => _whitePlate,
      PanelIconArt.chatgpt => _chatgpt(compact),
      PanelIconArt.openclaw => _openclaw(compact),
    };

double _rad(double degrees) => degrees * math.pi / 180;

Offset _polar(Offset center, double radius, double degrees) =>
    center + Offset.fromDirection(_rad(degrees), radius);

Shader _vertical(Color top, Color bottom, [Rect area = _plate]) =>
    LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [top, bottom],
    ).createShader(area);

Paint _fill(Color color) => Paint()..color = color;

Paint _ink([Color top = _white, Color bottom = _paper]) =>
    Paint()..shader = _vertical(top, bottom);

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _inkStroke(double width) =>
    _stroke(_white, width)..shader = _vertical(_white, _paper);

Path _disc(Offset center, double radius) =>
    Path()..addOval(Rect.fromCircle(center: center, radius: radius));

Path _rounded(Rect rect, double radius) => Path()
  ..addRSuperellipse(
    RSuperellipse.fromRectAndRadius(rect, Radius.circular(radius)),
  );

Path _pill(Rect rect) => _rounded(rect, rect.shortestSide / 2);

Path _arch(Rect rect, double top, {double bottom = 0}) =>
    Path()..addRSuperellipse(
      RSuperellipse.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(top),
        topRight: Radius.circular(top),
        bottomLeft: Radius.circular(bottom),
        bottomRight: Radius.circular(bottom),
      ),
    );

Path _turned(Path path, double degrees, Offset pivot) => path
    .shift(-pivot)
    .transform(Matrix4.rotationZ(_rad(degrees)).storage)
    .shift(pivot);

Path _minus(Path path, Path cut) =>
    Path.combine(PathOperation.difference, path, cut);

_Drawing _terminal(bool compact) {
  final width = compact ? 64.0 : 46.0;
  final green = Paint()
    ..color = const Color(0xFF42D77D)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final prompt = Path()
    ..moveTo(318, 376)
    ..lineTo(454, 512)
    ..lineTo(318, 648);
  final dash = Path()
    ..moveTo(516, 636)
    ..lineTo(700, 636);
  return _Drawing(const Color(0xFF31343B), const Color(0xFF101216), [
    _Mark(prompt, green),
    _Mark(dash, green),
  ]);
}

_Drawing _status(bool compact) {
  final grid = Path();
  for (var at = 203.0; at < 924; at += 103) {
    grid
      ..moveTo(at, 100)
      ..lineTo(at, 924)
      ..moveTo(100, at)
      ..lineTo(924, at);
  }
  final pulse = Path()
    ..moveTo(100, 560)
    ..lineTo(296, 560)
    ..quadraticBezierTo(338, 494, 380, 560)
    ..lineTo(424, 560)
    ..lineTo(454, 610)
    ..lineTo(512, 278)
    ..lineTo(578, 750)
    ..lineTo(622, 560)
    ..lineTo(652, 560)
    ..quadraticBezierTo(708, 468, 764, 560)
    ..lineTo(924, 560);
  const glow = Color(0x163BE06B);
  return _Drawing(const Color(0xFF3C3C41), const Color(0xFF09090B), [
    if (!compact)
      _Mark(grid, _stroke(const Color(0x17FFFFFF), 5), casts: false),
    _Mark(pulse, _stroke(glow, compact ? 170 : 132), casts: false),
    _Mark(pulse, _stroke(glow, compact ? 120 : 88), casts: false),
    _Mark(
      pulse,
      _stroke(const Color(0xFF3BE06B), compact ? 78 : 36),
      casts: false,
    ),
  ], lift: 0);
}

_Drawing _activity(bool compact) {
  const floor = 776.0;
  final width = compact ? 112.0 : 92.0;
  Path bar(double left, double top, Color color) =>
      _rounded(Rect.fromLTRB(left, top, left + width, floor), width * 0.3);
  final bars = [
    (226.0, 526.0, const Color(0xFF64D2FF)),
    (382.0, 356.0, const Color(0xFF30D158)),
    (538.0, 452.0, const Color(0xFFFFD60A)),
    (694.0, 262.0, const Color(0xFFFF9F0A)),
  ];
  return _Drawing(const Color(0xFFF4F6FB), const Color(0xFFDDE2EC), [
    _Mark(
      _pill(const Rect.fromLTRB(186, 792, 838, 830)),
      _fill(const Color(0xFFC6CCD8)),
      casts: false,
    ),
    for (final (left, top, color) in bars)
      _Mark(bar(left, top, color), _fill(color), casts: false),
  ], lift: 0);
}

_Drawing _lines(bool compact) {
  const orbit = 286.0;
  const stops = [(-112.0, 70.0), (-22.0, 58.0), (68.0, 66.0), (158.0, 56.0)];
  final spokes = Path();
  final nodes = Path();
  for (final (angle, radius) in stops) {
    final node = _polar(_middle, orbit, angle);
    spokes
      ..moveTo(_middle.dx, _middle.dy)
      ..lineTo(node.dx, node.dy);
    nodes.addOval(
      Rect.fromCircle(center: node, radius: compact ? radius + 22 : radius),
    );
  }
  return _Drawing(const Color(0xFF7D7BFF), const Color(0xFF3A36D4), [
    if (!compact)
      _Mark(
        _disc(_middle, orbit),
        _stroke(const Color(0x73FFFFFF), 20),
        casts: false,
      ),
    _Mark(spokes, _inkStroke(compact ? 60 : 38)),
    _Mark(nodes, _ink()),
    _Mark(_disc(_middle, compact ? 116 : 100), _ink()),
  ]);
}

_Drawing _visitors(bool compact) {
  Path person(Offset head, double radius, Rect torso, double grow) => Path()
    ..addOval(Rect.fromCircle(center: head, radius: radius + grow))
    ..addPath(
      _arch(torso.inflate(grow), torso.width / 2 + grow, bottom: 48 + grow),
      Offset.zero,
    );
  const frontHead = Offset(574, 396);
  const frontTorso = Rect.fromLTRB(404, 536, 744, 776);
  final back = _minus(
    person(
      const Offset(372, 430),
      86,
      const Rect.fromLTRB(226, 560, 518, 756),
      0,
    ),
    person(frontHead, 102, frontTorso, 28),
  );
  return _Drawing(const Color(0xFFFFB648), const Color(0xFFF2730F), [
    _Mark(back, _ink(const Color(0xFFFFF3E6), const Color(0xFFFFD9B0))),
    _Mark(person(frontHead, 102, frontTorso, 0), _ink()),
  ]);
}

_Drawing _exits(bool compact) {
  final fork = Path()
    ..moveTo(512, 828)
    ..lineTo(512, 604)
    ..cubicTo(512, 480, 388, 398, 300, 310)
    ..moveTo(512, 604)
    ..cubicTo(512, 480, 636, 398, 724, 310)
    ..moveTo(300, 452)
    ..lineTo(300, 310)
    ..lineTo(442, 310)
    ..moveTo(724, 452)
    ..lineTo(724, 310)
    ..lineTo(582, 310);
  return _Drawing(const Color(0xFFD27EFF), const Color(0xFF8A2FE0), [
    _Mark(fork, _inkStroke(compact ? 92 : 64)),
  ]);
}

_Drawing _rules(bool compact) {
  const rows = [
    (y: 360.0, end: 560.0, action: Color(0xFF34C759)),
    (y: 512.0, end: 470.0, action: Color(0xFF0A84FF)),
    (y: 664.0, end: 524.0, action: Color(0xFFFF3B30)),
  ];
  final half = compact ? 44.0 : 30.0;
  final patterns = Path();
  final arrows = Path();
  final actions = <_Mark>[];
  for (final row in rows) {
    patterns.addPath(
      _pill(Rect.fromLTRB(232, row.y - half, row.end, row.y + half)),
      Offset.zero,
    );
    arrows.addPolygon([
      Offset(594, row.y - 30),
      Offset(626, row.y),
      Offset(594, row.y + 30),
    ], false);
    actions.add(
      _Mark(
        _pill(Rect.fromLTRB(664, row.y - half - 10, 792, row.y + half + 10)),
        _fill(row.action),
      ),
    );
  }
  return _Drawing(_white, const Color(0xFFE1E4EA), [
    _Mark(patterns, _fill(const Color(0xFFC2C6CF))),
    if (!compact) _Mark(arrows, _stroke(const Color(0xFF9DA2AC), 20)),
    ...actions,
  ], lift: 0.1);
}

_Drawing _reach(bool compact) {
  const center = _middle;
  const lead = 330.0;
  const trail = 256.0;
  const reach = 344.0;
  final rings = Path();
  for (final radius
      in compact ? const [176.0, 336.0] : const [118.0, 230.0, 342.0]) {
    rings.addOval(Rect.fromCircle(center: center, radius: radius));
  }
  final scope = Rect.fromCircle(center: center, radius: reach);
  final sweep = Path()
    ..moveTo(center.dx, center.dy)
    ..arcTo(scope, _rad(trail), _rad(lead - trail), false)
    ..close();
  final beam = _polar(center, reach, lead);
  return _Drawing(const Color(0xFF62E283), const Color(0xFF12A044), [
    _Mark(
      rings,
      _stroke(const Color(0x99FFFFFF), compact ? 30 : 18),
      casts: false,
    ),
    _Mark(
      sweep,
      Paint()
        ..shader = SweepGradient(
          startAngle: _rad(trail),
          endAngle: _rad(lead),
          colors: const [Color(0x00FFFFFF), Color(0x8CFFFFFF)],
        ).createShader(scope),
      casts: false,
    ),
    _Mark(
      Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(beam.dx, beam.dy),
      _inkStroke(compact ? 44 : 26),
    ),
    _Mark(_disc(center, compact ? 60 : 42), _ink()),
    if (!compact) _Mark(_disc(_polar(center, 230, 290), 32), _ink()),
  ]);
}

_Drawing _attacks(bool compact) {
  final shield = Path()
    ..moveTo(512, 232)
    ..cubicTo(588, 282, 666, 302, 728, 304)
    ..quadraticBezierTo(754, 305, 754, 332)
    ..lineTo(754, 512)
    ..cubicTo(754, 678, 644, 782, 512, 836)
    ..cubicTo(380, 782, 270, 678, 270, 512)
    ..lineTo(270, 332)
    ..quadraticBezierTo(270, 305, 296, 304)
    ..cubicTo(358, 302, 436, 282, 512, 232)
    ..close();
  final bolt = Path()
    ..addPolygon(const [
      Offset(556, 344),
      Offset(402, 568),
      Offset(498, 568),
      Offset(466, 732),
      Offset(624, 494),
      Offset(526, 494),
    ], true);
  return _Drawing(const Color(0xFFFF5D57), const Color(0xFFC4132A), [
    _Mark(compact ? shield : _minus(shield, bolt), _ink()),
  ]);
}

_Drawing _store(bool compact) {
  final handle = Path()
    ..moveTo(404, 480)
    ..lineTo(404, 404)
    ..cubicTo(404, 268, 620, 268, 620, 404)
    ..lineTo(620, 480);
  final arrow = Path()
    ..moveTo(512, 512)
    ..lineTo(512, 700)
    ..moveTo(436, 626)
    ..lineTo(512, 702)
    ..lineTo(588, 626);
  return _Drawing(const Color(0xFF4AB8FF), const Color(0xFF0A5FE6), [
    _Mark(handle, _inkStroke(compact ? 64 : 44)),
    _Mark(_rounded(const Rect.fromLTRB(290, 420, 734, 804), 76), _ink()),
    if (!compact)
      _Mark(arrow, _stroke(const Color(0xFF1E74EE), 46), casts: false),
  ]);
}

_Drawing _audit(bool compact) {
  const center = Offset(512, 520);
  const radius = 252.0;
  const start = 204.0;
  final width = compact ? 76.0 : 52.0;
  final ring = Path()
    ..addArc(
      Rect.fromCircle(center: center, radius: radius),
      _rad(start),
      _rad(296),
    );
  final at = _polar(center, radius, start);
  final along = Offset.fromDirection(_rad(start - 90));
  final out = Offset.fromDirection(_rad(start));
  final head = Path()
    ..addPolygon([
      at + along * width * 1.7,
      at + out * width * 1.55 - along * width * 0.5,
      at - out * width * 1.55 - along * width * 0.5,
    ], true);
  final hands = Path()
    ..moveTo(512, 372)
    ..lineTo(512, 520)
    ..lineTo(608, 580);
  return _Drawing(const Color(0xFF4FD9D6), const Color(0xFF0A8AA2), [
    _Mark(ring, _inkStroke(width)),
    _Mark(head, _inkStroke(width * 0.3)),
    _Mark(head, _ink()),
    _Mark(hands, _inkStroke(width * 0.85)),
  ]);
}

_Drawing _logs(bool compact) {
  const time = Color(0xFF747983);
  const text = Color(0xFFD7DAE0);
  const warning = Color(0xFFFFD43B);
  const error = Color(0xFFFF6B5E);
  final rows = compact
      ? const [
          (y: 380.0, runs: [(216.0, 760.0, text)]),
          (y: 512.0, runs: [(216.0, 640.0, warning)]),
          (y: 644.0, runs: [(216.0, 704.0, text)]),
        ]
      : const [
          (y: 292.0, runs: [(216.0, 318.0, time), (346.0, 604.0, text)]),
          (y: 372.0, runs: [(216.0, 318.0, time), (346.0, 716.0, text)]),
          (
            y: 452.0,
            runs: [
              (216.0, 318.0, time),
              (346.0, 514.0, warning),
              (542.0, 652.0, text),
            ],
          ),
          (y: 532.0, runs: [(216.0, 318.0, time), (346.0, 566.0, text)]),
          (
            y: 612.0,
            runs: [
              (216.0, 318.0, time),
              (346.0, 470.0, error),
              (498.0, 690.0, text),
            ],
          ),
          (y: 692.0, runs: [(216.0, 318.0, time), (346.0, 628.0, text)]),
          (y: 772.0, runs: [(216.0, 318.0, time), (346.0, 500.0, text)]),
        ];
  final half = compact ? 34.0 : 17.0;
  final inks = <Color, Path>{};
  for (final row in rows) {
    for (final (from, to, color) in row.runs) {
      (inks[color] ??= Path()).addPath(
        _pill(Rect.fromLTRB(from, row.y - half, to, row.y + half)),
        Offset.zero,
      );
    }
  }
  return _Drawing(const Color(0xFF4B4F58), const Color(0xFF1C1E23), [
    for (final MapEntry(key: color, value: path) in inks.entries)
      _Mark(path, _fill(color), casts: false),
  ], lift: 0);
}

Path _gear(
  Offset center, {
  required int teeth,
  required double outer,
  required double root,
  required double hole,
}) {
  final step = 360 / teeth;
  final path = Path();
  final rootCircle = Rect.fromCircle(center: center, radius: root);
  for (var tooth = 0; tooth < teeth; tooth++) {
    final at = tooth * step;
    final points = [
      _polar(center, root, at - step * 0.3),
      _polar(center, outer, at - step * 0.17),
      _polar(center, outer, at + step * 0.17),
      _polar(center, root, at + step * 0.3),
    ];
    if (tooth == 0) {
      path.moveTo(points.first.dx, points.first.dy);
    }
    for (final point in points) {
      path.lineTo(point.dx, point.dy);
    }
    path.arcTo(rootCircle, _rad(at + step * 0.3), _rad(step * 0.4), false);
  }
  return path
    ..close()
    ..addOval(Rect.fromCircle(center: center, radius: hole))
    ..fillType = PathFillType.evenOdd;
}

_Drawing _settings(bool compact) {
  final metal = _ink(const Color(0xFF6E6E76), const Color(0xFF2A2A2F));
  final gear = _gear(
    _middle,
    teeth: compact ? 10 : 16,
    outer: 334,
    root: 290,
    hole: compact ? 124 : 204,
  );
  final spokes = Path();
  for (var spoke = 0; spoke < 6; spoke++) {
    final from = _polar(_middle, 100, spoke * 60.0 + 30);
    final to = _polar(_middle, 216, spoke * 60.0 + 30);
    spokes
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  return _Drawing(const Color(0xFFE6E6EB), const Color(0xFF9D9DA6), [
    _Mark(gear, metal),
    _Mark(gear, _stroke(_white, 18)..shader = metal.shader, casts: false),
    if (!compact) ...[
      _Mark(spokes, _stroke(_white, 46)..shader = metal.shader),
      _Mark(_disc(_middle, 104), _stroke(_white, 58)..shader = metal.shader),
    ],
  ], lift: 0.28);
}

_Drawing _account(bool compact) {
  Path lock(double grow) => Path.combine(
    PathOperation.union,
    _rounded(const Rect.fromLTRB(588, 606, 798, 792).inflate(grow), 40 + grow),
    _arch(const Rect.fromLTRB(620, 476, 766, 650).inflate(grow), 73 + grow),
  );
  final shackleHole = _arch(const Rect.fromLTRB(654, 510, 732, 650), 39);
  final keyhole = Path()
    ..addOval(Rect.fromCircle(center: const Offset(693, 680), radius: 22))
    ..addPath(_pill(const Rect.fromLTRB(683, 684, 703, 742)), Offset.zero);
  final person = Path()
    ..addOval(Rect.fromCircle(center: const Offset(448, 368), radius: 112))
    ..addPath(
      _arch(const Rect.fromLTRB(262, 532, 634, 800), 186, bottom: 52),
      Offset.zero,
    );
  return _Drawing(const Color(0xFFFF7398), const Color(0xFFDD2159), [
    _Mark(_minus(person, lock(30)), _ink()),
    _Mark(
      _minus(_minus(lock(0), shackleHole), compact ? Path() : keyhole),
      _ink(const Color(0xFFFFE27A), const Color(0xFFF6B100)),
    ),
  ]);
}

_Drawing _nginx(bool compact) {
  final hexagon = Path()
    ..addPolygon([
      for (var corner = 0; corner < 6; corner++)
        _polar(_middle, 300, corner * 60.0 - 90),
    ], true);
  final letter = Path()
    ..addPolygon(const [
      Offset(398, 370),
      Offset(460, 370),
      Offset(460, 654),
      Offset(398, 654),
    ], true)
    ..addPolygon(const [
      Offset(398, 370),
      Offset(460, 370),
      Offset(626, 654),
      Offset(564, 654),
    ], true)
    ..addPolygon(const [
      Offset(564, 370),
      Offset(626, 370),
      Offset(626, 654),
      Offset(564, 654),
    ], true);
  return _Drawing(const Color(0xFF16B653), const Color(0xFF00792E), [
    _Mark(hexagon, _inkStroke(compact ? 84 : 60)),
    _Mark(letter, _ink()),
  ]);
}

_Drawing _caddy(bool compact) {
  final shackle = _minus(
    _arch(const Rect.fromLTRB(350, 232, 674, 520), 162),
    _arch(const Rect.fromLTRB(414, 296, 610, 520), 98),
  );
  final keyhole = Path()
    ..addOval(Rect.fromCircle(center: const Offset(512, 592), radius: 50))
    ..addPath(_pill(const Rect.fromLTRB(490, 600, 534, 706)), Offset.zero);
  final body = _rounded(const Rect.fromLTRB(286, 452, 738, 800), 86);
  return _Drawing(const Color(0xFF3ADBB0), const Color(0xFF0B8F70), [
    _Mark(shackle, _ink()),
    _Mark(compact ? body : _minus(body, keyhole), _ink()),
  ]);
}

_Drawing _docker(bool compact) {
  final whale = Path()
    ..moveTo(226, 552)
    ..lineTo(744, 552)
    ..cubicTo(766, 510, 806, 482, 854, 478)
    ..cubicTo(846, 526, 824, 558, 798, 580)
    ..cubicTo(766, 702, 640, 784, 468, 784)
    ..cubicTo(324, 784, 230, 690, 226, 552)
    ..close();
  const box = 72.0;
  const pitch = 84.0;
  final crates = Path();
  for (final (row, first, last) in const [(0, 0, 4), (1, 1, 3), (2, 3, 3)]) {
    for (var column = first; column <= last; column++) {
      crates.addPath(
        _rounded(
          Rect.fromLTWH(292 + pitch * column, 468 - pitch * row, box, box),
          12,
        ),
        Offset.zero,
      );
    }
  }
  return _Drawing(const Color(0xFF48B0F8), const Color(0xFF167AD4), [
    _Mark(
      compact ? whale : _minus(whale, _disc(const Offset(316, 624), 20)),
      _ink(),
    ),
    _Mark(crates, _ink()),
  ]);
}

_Drawing _vnstat(bool compact) {
  const floor = 770.0;
  const bar = 56.0;
  const heights = [
    (250.0, 150.0),
    (384.0, 232.0),
    (196.0, 118.0),
    (452.0, 290.0),
  ];
  final received = Path();
  final sent = Path();
  var left = 208.0;
  for (final (down, up) in heights) {
    received.addPath(
      _rounded(Rect.fromLTRB(left, floor - down, left + bar, floor), 16),
      Offset.zero,
    );
    sent.addPath(
      _rounded(
        Rect.fromLTRB(left + bar + 10, floor - up, left + bar * 2 + 10, floor),
        16,
      ),
      Offset.zero,
    );
    left += bar * 2 + 10 + 40;
  }
  return _Drawing(_white, const Color(0xFFDFE4EC), [
    _Mark(received, _ink(const Color(0xFF3B9BFF), const Color(0xFF0A60E0))),
    _Mark(sent, _ink(const Color(0xFF5FE0C2), const Color(0xFF10A88E))),
    _Mark(
      Path()
        ..moveTo(196, floor + 2)
        ..lineTo(828, floor + 2),
      _stroke(const Color(0xFFADB3BE), compact ? 24 : 14),
      casts: false,
    ),
  ], lift: 0.12);
}

_Drawing _iperf3(bool compact) {
  const center = Offset(512, 590);
  const radius = 284.0;
  const needle = 306.0;
  final dial = Path()
    ..addArc(
      Rect.fromCircle(center: center, radius: radius),
      _rad(150),
      _rad(240),
    );
  final ticks = Path();
  for (var tick = 0; tick <= 8; tick++) {
    final from = _polar(center, 190, 150 + tick * 30.0);
    final to = _polar(center, 214, 150 + tick * 30.0);
    ticks
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  final tip = _polar(center, 236, needle);
  return _Drawing(const Color(0xFF2E3B5C), const Color(0xFF0A1020), [
    _Mark(
      dial,
      _stroke(_white, compact ? 96 : 66)
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF5AC8FA),
            Color(0xFF34D35F),
            Color(0xFFFFD60A),
            Color(0xFFFF453A),
          ],
        ).createShader(const Rect.fromLTRB(228, 300, 796, 600)),
      casts: false,
    ),
    if (!compact)
      _Mark(ticks, _stroke(const Color(0x80FFFFFF), 14), casts: false),
    _Mark(
      Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(tip.dx, tip.dy),
      _inkStroke(compact ? 52 : 32),
    ),
    _Mark(_disc(center, compact ? 70 : 52), _ink()),
  ], lift: 0.3);
}

_Drawing _htop(bool compact) {
  const meters = [
    (356.0, 13, 3, 0),
    (460.0, 6, 2, 1),
    (564.0, 16, 2, 2),
    (668.0, 4, 1, 0),
  ];
  const tick = 12.0;
  const pitch = 22.0;
  const green = Color(0xFF3BE06B);
  const red = Color(0xFFFF5147);
  const blue = Color(0xFF4C9DFF);
  final brackets = Path();
  final inks = {green: Path(), red: Path(), blue: Path()};
  for (final (y, user, kernel, nice) in meters) {
    brackets
      ..addPolygon([
        Offset(254, y - 40),
        Offset(232, y - 40),
        Offset(232, y + 40),
        Offset(254, y + 40),
      ], false)
      ..addPolygon([
        Offset(770, y - 40),
        Offset(792, y - 40),
        Offset(792, y + 40),
        Offset(770, y + 40),
      ], false);
    var x = 262.0;
    for (final (color, count) in [(green, user), (red, kernel), (blue, nice)]) {
      if (compact) {
        inks[color]!.addRect(
          Rect.fromLTRB(x, y - 30, x + pitch * count, y + 30),
        );
        x += pitch * count;
        continue;
      }
      for (var cell = 0; cell < count; cell++) {
        inks[color]!.addRect(Rect.fromLTRB(x, y - 28, x + tick, y + 28));
        x += pitch;
      }
    }
  }
  return _Drawing(const Color(0xFF26262B), const Color(0xFF020203), [
    if (!compact)
      _Mark(brackets, _stroke(const Color(0xFF8E8E96), 14), casts: false),
    for (final MapEntry(key: color, value: path) in inks.entries)
      _Mark(path, _fill(color), casts: false),
  ], lift: 0);
}

_Drawing _fail2ban(bool compact) {
  final bar = Rect.fromCenter(
    center: _middle,
    width: 420,
    height: compact ? 150 : 124,
  );
  return _Drawing(_white, const Color(0xFFE1E4EA), [
    _Mark(
      _minus(_disc(_middle, 300), _pill(bar)),
      _ink(const Color(0xFFFF5A4F), const Color(0xFFCF1C2C)),
    ),
  ], lift: 0.12);
}

Path _ray(
  Offset center,
  double degrees,
  double length,
  double base,
  double tip,
) {
  final along = Offset.fromDirection(_rad(degrees));
  final across = Offset(-along.dy, along.dx);
  final root = center + along * 40;
  final end = center + along * length;
  final start = root + across * base;
  final out = end + across * tip;
  final back = root - across * base;
  return Path()
    ..moveTo(start.dx, start.dy)
    ..lineTo(out.dx, out.dy)
    ..arcTo(
      Rect.fromCircle(center: end, radius: tip),
      _rad(degrees + 90),
      -math.pi,
      false,
    )
    ..lineTo(back.dx, back.dy)
    ..close();
}

_Drawing _claude(bool compact) {
  const rays = [
    (304.0, 0.0),
    (262.0, 4.0),
    (296.0, -3.0),
    (250.0, 5.0),
    (310.0, -2.0),
    (270.0, 3.0),
    (288.0, -4.0),
    (246.0, 2.0),
    (306.0, -5.0),
    (266.0, 3.0),
    (294.0, -2.0),
    (256.0, 4.0),
  ];
  final count = compact ? 8 : 12;
  final spark = Path();
  for (var ray = 0; ray < count; ray++) {
    final (reach, tilt) = rays[ray];
    spark.addPath(
      _ray(
        _middle,
        ray * 360 / count - 90 + tilt,
        reach,
        compact ? 54 : 40,
        compact ? 30 : 21,
      ),
      Offset.zero,
    );
  }
  final cream = _ink(const Color(0xFFFFF7EC), const Color(0xFFF2DFC6));
  return _Drawing(const Color(0xFFE68D6B), const Color(0xFFC65C3A), [
    _Mark(spark, cream),
    _Mark(_disc(_middle, 76), cream),
  ]);
}

_Drawing _chatgpt(bool compact) {
  const reach = 150.0;
  const tilt = 34.0;
  const radius = 66.0;
  const straight = 74.0;
  // The seams between a link's over and under halves sit this far before its
  // tips, clear of the crossings, so no crossing lands on a seam.
  const lead = 60.0;
  final width = compact ? 60.0 : 44.0;
  Rect end(double x) => Rect.fromCircle(center: Offset(x, 0), radius: radius);
  final link =
      (Path()
            ..addArc(end(-straight), math.pi, math.pi / 2)
            ..lineTo(straight, -radius)
            ..arcTo(end(straight), -math.pi / 2, math.pi, false)
            ..lineTo(-straight, radius)
            ..arcTo(end(-straight), math.pi / 2, math.pi / 2, false))
          .computeMetrics()
          .single;
  final half = link.length / 2;
  final over = Path();
  final under = Path();
  for (var turn = 0; turn < 6; turn++) {
    final angle = turn * 60.0 - 90;
    final at = _polar(_middle, reach, angle);
    Path placed(double from, double to) =>
        _turned(link.extractPath(from, to).shift(at), angle + 90 + tilt, at);
    over
      ..addPath(placed(link.length - lead, link.length), Offset.zero)
      ..addPath(placed(0, half - lead), Offset.zero);
    under.addPath(placed(half - lead, link.length - lead), Offset.zero);
  }
  const paper = Color(0xFFE8E8EC);
  final ink = _stroke(const Color(0xFF111113), width);
  return _Drawing(_white, paper, [
    _Mark(under, ink, casts: false),
    _Mark(
      over,
      _stroke(_white, width + 36)
        ..strokeCap = StrokeCap.butt
        ..shader = _vertical(_white, paper),
      casts: false,
    ),
    _Mark(over, ink, casts: false),
  ], lift: 0);
}

_Drawing _openclaw(bool compact) {
  final hull = Path()
    ..moveTo(512, 120)
    ..cubicTo(640, 150, 702, 330, 702, 540)
    ..cubicTo(702, 720, 620, 840, 512, 840)
    ..cubicTo(404, 840, 322, 720, 322, 540)
    ..cubicTo(322, 330, 384, 150, 512, 120)
    ..close();
  final gap = Path()
    ..moveTo(504, 560)
    ..cubicTo(398, 470, 402, 230, 474, 100)
    ..lineTo(528, 100)
    ..cubicTo(598, 230, 608, 470, 504, 560)
    ..close();
  final edge = gap.computeMetrics().single;
  final teeth = Path();
  if (!compact) {
    for (final share in const [0.13, 0.25, 0.75, 0.87]) {
      teeth.addOval(
        Rect.fromCircle(
          center: edge.getTangentForOffset(edge.length * share)!.position,
          radius: 22,
        ),
      );
    }
  }
  final claw = Path.combine(PathOperation.union, _minus(hull, gap), teeth);
  return _Drawing(const Color(0xFFFF6E50), const Color(0xFFD42B1C), [
    _Mark(
      _turned(claw, 38, _middle)
          .transform(Matrix4.diagonal3Values(0.9, 0.9, 1).storage)
          .shift(const Offset(28, 92)),
      _ink(const Color(0xFFFFF6F2), const Color(0xFFFFD6C9)),
    ),
  ]);
}

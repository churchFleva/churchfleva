// Automatic FlutterFlow imports
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:async';
import 'dart:math' as math;

class OnSplashScreen extends StatefulWidget {
  const OnSplashScreen({
    super.key,
    this.width,
    this.height,
    this.logoDarkMode,
    this.logoWhiteMode,
    this.churchName,
    this.tagline,
    this.enablePages,
    this.autoAdvance,
    this.onloads,
  });

  final double? width;
  final double? height;
  final String? logoDarkMode;
  final String? logoWhiteMode;
  final String? churchName;
  final String? tagline;
  final bool? enablePages;
  final bool? autoAdvance;
  final Future Function()? onloads;

  @override
  State<OnSplashScreen> createState() => _OnSplashScreenState();
}

class _OnSplashScreenState extends State<OnSplashScreen>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _pulseController;
  late final AnimationController _orbitController;
  late final AnimationController _progressController;
  Timer? _pageTimer;
  int _pageIndex = 0;

  static const _deep = Color(0xFF051F2A);
  static const _tealLight = Color(0xFF1A7A96);
  static const _green = Color(0xFF0A841F);
  static const _greenLight = Color(0xFF6DC97A);
  static const _cream = Color(0xFFF5FAFB);

  static const _pages = [
    _SplashPageData(
      icon: Icons.church_rounded,
      title: 'ChurchFleva',
      subtitle: 'Your church, connected',
      caption: 'One home for worship, fellowship, events, sermons and giving.',
    ),
    _SplashPageData(
      icon: Icons.groups_2_rounded,
      title: 'Stay Close',
      subtitle: 'Community in motion',
      caption: 'Find announcements, groups, birthdays and prayer moments fast.',
    ),
    _SplashPageData(
      icon: Icons.auto_stories_rounded,
      title: 'Grow Daily',
      subtitle: 'Word, sermons and discipleship',
      caption: 'Carry the life of the church with you through the week.',
    ),
  ];

  bool get _showPages => widget.enablePages ?? true;
  bool get _shouldAutoAdvance => widget.autoAdvance ?? true;
  int get _pageCount => _showPages ? _pages.length : 1;

  String? get _logoUrl {
    if (widget.logoDarkMode?.isNotEmpty == true) return widget.logoDarkMode;
    if (widget.logoWhiteMode?.isNotEmpty == true) return widget.logoWhiteMode;
    return null;
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7000),
    )..repeat();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..forward();

    if (_pageCount > 1 && _shouldAutoAdvance) {
      _pageTimer = Timer.periodic(const Duration(milliseconds: 2600), (_) {
        if (!mounted || !_pageController.hasClients) return;
        final next = (_pageIndex + 1) % _pageCount;
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
        );
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onloads?.call());
  }

  @override
  void dispose() {
    _pageTimer?.cancel();
    _pageController.dispose();
    _pulseController.dispose();
    _orbitController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = widget.width ?? size.width;
    final height = widget.height ?? size.height;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_deep, Color(0xFF062E3A), Color(0xFF07161F)],
              ),
            ),
            child: SizedBox.expand(),
          ),
          _SplashAura(
            pulse: _pulseController,
            alignment: const Alignment(-0.75, -0.88),
            color: _tealLight.withOpacity(.18),
            size: width * .9,
          ),
          _SplashAura(
            pulse: _pulseController,
            alignment: const Alignment(.8, .72),
            color: _green.withOpacity(.16),
            size: width,
            reverse: true,
          ),
          AnimatedBuilder(
            animation: _orbitController,
            builder: (context, _) {
              final ringSize = width.clamp(220, 300).toDouble();
              return Align(
                alignment: const Alignment(0, -.17),
                child: Transform.rotate(
                  angle: _orbitController.value * math.pi * 2,
                  child: CustomPaint(
                    size: Size(ringSize, ringSize),
                    painter: _SplashRingPainter(
                      color: Colors.white.withOpacity(.16),
                    ),
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 24),
                _SplashBrandPill(churchName: widget.churchName),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: _pageCount > 1
                        ? const BouncingScrollPhysics()
                        : const NeverScrollableScrollPhysics(),
                    itemCount: _pageCount,
                    onPageChanged: (value) => setState(() {
                      _pageIndex = value;
                      _progressController
                        ..reset()
                        ..forward();
                    }),
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return _SplashPage(
                        data: index == 0 && widget.tagline?.isNotEmpty == true
                            ? page.copyWith(subtitle: widget.tagline!)
                            : page,
                        logoUrl: index == 0 ? _logoUrl : null,
                        pulse: _pulseController,
                      );
                    },
                  ),
                ),
                _SplashBottomBar(
                  progress: _progressController,
                  pageIndex: _pageIndex,
                  pageCount: _pageCount,
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashPage extends StatelessWidget {
  const _SplashPage({required this.data, required this.pulse, this.logoUrl});

  final _SplashPageData data;
  final AnimationController pulse;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final markSize = constraints.maxWidth.clamp(96, 132).toDouble();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: pulse,
                builder: (context, _) {
                  return Container(
                    width: markSize,
                    height: markSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(.08),
                      border: Border.all(color: Colors.white.withOpacity(.2)),
                      boxShadow: [
                        BoxShadow(
                          color: _OnSplashScreenState._tealLight.withOpacity(
                            .28 + pulse.value * .12,
                          ),
                          blurRadius: 34 + pulse.value * 18,
                          spreadRadius: 2 + pulse.value * 5,
                        ),
                      ],
                    ),
                    child: logoUrl?.isNotEmpty == true
                        ? ClipOval(
                            child: Image.network(
                              logoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _SplashFallbackIcon(icon: data.icon),
                            ),
                          )
                        : _SplashFallbackIcon(icon: data.icon),
                  );
                },
              ),
              const SizedBox(height: 34),
              Text(
                data.title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                  height: 1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                data.subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _OnSplashScreenState._greenLight,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 310),
                child: Text(
                  data.caption,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _OnSplashScreenState._cream.withOpacity(.72),
                    fontSize: 14,
                    height: 1.45,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SplashFallbackIcon extends StatelessWidget {
  const _SplashFallbackIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(icon, color: _OnSplashScreenState._greenLight, size: 52),
    );
  }
}

class _SplashBottomBar extends StatelessWidget {
  const _SplashBottomBar({
    required this.progress,
    required this.pageIndex,
    required this.pageCount,
  });

  final AnimationController progress;
  final int pageIndex;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 34),
      child: Column(
        children: [
          if (pageCount > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(pageCount, (index) {
                final active = index == pageIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  width: active ? 24 : 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: active
                        ? _OnSplashScreenState._greenLight
                        : Colors.white.withOpacity(.22),
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }),
            ),
          if (pageCount > 1) const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 4,
              color: Colors.white.withOpacity(.1),
              child: AnimatedBuilder(
                animation: progress,
                builder: (context, _) {
                  return FractionallySizedBox(
                    widthFactor: progress.value,
                    alignment: Alignment.centerLeft,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _OnSplashScreenState._tealLight,
                            _OnSplashScreenState._greenLight,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            pageIndex == pageCount - 1
                ? 'Preparing your church home'
                : 'Loading ChurchFleva',
            style: TextStyle(
              color: Colors.white.withOpacity(.44),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashBrandPill extends StatelessWidget {
  const _SplashBrandPill({this.churchName});

  final String? churchName;

  @override
  Widget build(BuildContext context) {
    final label =
        churchName?.isNotEmpty == true ? churchName! : 'ChurchFleva Tanzania';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.08),
        border: Border.all(color: Colors.white.withOpacity(.16)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: _OnSplashScreenState._cream,
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SplashAura extends StatelessWidget {
  const _SplashAura({
    required this.pulse,
    required this.alignment,
    required this.color,
    required this.size,
    this.reverse = false,
  });

  final AnimationController pulse;
  final Alignment alignment;
  final Color color;
  final double size;
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: AnimatedBuilder(
        animation: pulse,
        builder: (context, _) {
          final value = reverse ? 1 - pulse.value : pulse.value;
          return Transform.scale(
            scale: .88 + value * .18,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [color, Colors.transparent],
                  stops: const [.05, .72],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SplashRingPainter extends CustomPainter {
  const _SplashRingPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final radius = math.min(size.width, size.height) / 2 - 2;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: radius,
    );

    for (var i = 0; i < 14; i++) {
      final start = i * math.pi * 2 / 14;
      canvas.drawArc(rect, start, math.pi / 14, false, paint);
    }
  }

  @override
  bool shouldRepaint(_SplashRingPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SplashPageData {
  const _SplashPageData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.caption,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String caption;

  _SplashPageData copyWith({String? subtitle}) {
    return _SplashPageData(
      icon: icon,
      title: title,
      subtitle: subtitle ?? this.subtitle,
      caption: caption,
    );
  }
}

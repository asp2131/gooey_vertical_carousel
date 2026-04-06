import 'package:flutter/material.dart';
import 'package:gooey_vertical_carousel/gooey_vertical_carousel.dart';

void main() {
  runApp(const GooeyExampleApp());
}

class GooeyExampleApp extends StatelessWidget {
  const GooeyExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gooey Vertical Carousel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const CarouselDemo(),
    );
  }
}

class CarouselDemo extends StatefulWidget {
  const CarouselDemo({super.key});

  @override
  State<CarouselDemo> createState() => _CarouselDemoState();
}

class _CarouselDemoState extends State<CarouselDemo> {
  final _controller = GooeyCarouselController();
  int _currentPage = 0;

  static const _pages = [
    _PageData(
      color: Color(0xFF1A1A2E),
      accentColor: Color(0xFF7B2FFF),
      emoji: '🌙',
      title: 'Nightfall',
      subtitle: 'Swipe up to explore',
    ),
    _PageData(
      color: Color(0xFF0F3460),
      accentColor: Color(0xFF00D4FF),
      emoji: '🌊',
      title: 'Deep Ocean',
      subtitle: 'Keep going',
    ),
    _PageData(
      color: Color(0xFF16213E),
      accentColor: Color(0xFFFF6B6B),
      emoji: '🌋',
      title: 'Magma Core',
      subtitle: 'Almost there',
    ),
    _PageData(
      color: Color(0xFF1B4332),
      accentColor: Color(0xFF52B788),
      emoji: '🌿',
      title: 'Ancient Forest',
      subtitle: 'You made it',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GooeyVerticalCarousel(
            controller: _controller,
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOutCubic,
            onPageChanged: (i) => setState(() => _currentPage = i),
            children: _pages
                .map((p) => _PageWidget(data: p))
                .toList(),
          ),

          // Dot indicator on the right edge
          Positioned(
            right: 24,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) {
                final active = i == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  width: 8,
                  height: active ? 28 : 8,
                  decoration: BoxDecoration(
                    color: active
                        ? Colors.white
                        : Colors.white.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),

          // Arrow buttons for accessibility / demo
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _NavButton(
                  icon: Icons.keyboard_arrow_up_rounded,
                  onTap: _controller.previous,
                ),
                const SizedBox(width: 20),
                _NavButton(
                  icon: Icons.keyboard_arrow_down_rounded,
                  onTap: _controller.next,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _PageData {
  const _PageData({
    required this.color,
    required this.accentColor,
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  final Color color;
  final Color accentColor;
  final String emoji;
  final String title;
  final String subtitle;
}

class _PageWidget extends StatelessWidget {
  const _PageWidget({required this.data});
  final _PageData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: data.color,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(data.emoji, style: const TextStyle(fontSize: 80)),
            const SizedBox(height: 24),
            Text(
              data.title,
              style: TextStyle(
                color: data.accentColor,
                fontSize: 40,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              data.subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.55),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}

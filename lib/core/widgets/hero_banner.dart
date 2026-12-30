import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../features/home/models/home_item.dart';

class HeroBanner extends StatefulWidget {
  final List<HomeItem> items;
  final void Function(HomeItem) onPlay;
  final void Function(HomeItem) onDetails;

  const HeroBanner({
    super.key,
    required this.items,
    required this.onPlay,
    required this.onDetails,
  });

  @override
  State<HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<HeroBanner> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;

  static const Map<String, Color> _leagueColors = {
    'Premier League': Color(0xFF37003C),
    'Champions League': Color(0xFF0A1F44),
    'Europa League': Color(0xFF1A1A1A),
    'La Liga': Color(0xFFFF4B44),
    'Serie A': Color(0xFF0066CC),
    'Bundesliga': Color(0xFFD20515),
    'Ligue 1': Color(0xFF1A2A6C),
    'Brasileirão Série A': Color(0xFF1A0DAB),
  };

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || widget.items.isEmpty) return;
      final next = (_index + 1) % widget.items.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final isMobile = MediaQuery.sizeOf(context).width < 700;

    return SizedBox(
      height: isMobile ? 150 : 180,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            onPageChanged: (i) {
              setState(() => _index = i);
              _startAutoPlay();
            },
            itemBuilder: (_, i) => _buildSlide(widget.items[i]),
          ),
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.items.length, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : Colors.white38,
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlide(HomeItem item) {
    final img = item.imageUrl ?? '';
    final league = item.title.trim();
    final bg = _leagueColors[league] ?? const Color(0xFFFFFFFF);

    return Container(
      color: bg,
      child: Row(
        children: [
          if (img.isNotEmpty)
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Image.asset(
                  img,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.emoji_events,
                    color: Colors.white38,
                    size: 64,
                  ),
                ),
              ),
            ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'DESTAQUE',
                      style: TextStyle(
                        color: Color(0xFF2D1B4E),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF2D1B4E),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if ((item.subtitle ?? '').isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle!,
                      style: const TextStyle(
                          color: Color(0xFF5A4A7A), fontSize: 13),
                    ),
                  ],
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () => widget.onPlay(item),
                    icon: const Icon(Icons.play_arrow, size: 16),
                    label: const Text('Assistir'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF2D1B4E),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      textStyle: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}



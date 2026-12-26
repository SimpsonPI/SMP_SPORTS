import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:iptv_player/core/widgets/tv_focusable.dart';
import 'package:iptv_player/features/epg/data/epg_xml_repository.dart';

class PlayerPlaylistSheet extends StatefulWidget {
  final List<dynamic> playlist;
  final int currentIndex;
  final void Function(int index, Map<String, dynamic> channel) onChannelSelected;
  final void Function(String streamId)? onResolutionSelected;
  final Map<String, EpgProgramItem?> epgByStreamId;

  const PlayerPlaylistSheet({
    super.key,
    required this.playlist,
    required this.currentIndex,
    required this.onChannelSelected,
    this.onResolutionSelected,
    this.epgByStreamId = const {},
  });

  @override
  State<PlayerPlaylistSheet> createState() => _PlayerPlaylistSheetState();
}

class _PlayerPlaylistSheetState extends State<PlayerPlaylistSheet> {
  ScrollController? _scrollController;
  static const double _itemExtentEstimate = 72;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.currentIndex <= 0) return;
      final controller = _scrollController;
      if (controller == null || !controller.hasClients) return;
      final offset = (widget.currentIndex * _itemExtentEstimate) - 40;
      final maxScroll = controller.position.maxScrollExtent;
      controller.jumpTo(offset.clamp(0.0, maxScroll).toDouble());
    });
  }

  @override
  void dispose() {
    _scrollController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF16110D).withValues(alpha: 0.55),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: const Border(
                top: BorderSide(color: Colors.white12),
              ),
            ),
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.6,
              minChildSize: 0.3,
              maxChildSize: 0.9,
              builder: (_, controller) {
                _scrollController = controller;
                return Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Canais da Categoria',
                          style: TextStyle(
                            color: Color(0xFFF5F1EA),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          itemCount: widget.playlist.length,
                          itemBuilder: (context, index) {
                            final ch = widget.playlist[index] as Map<String, dynamic>;
                            final streamId = ch['stream_id']?.toString() ?? '';
                            final program = widget.epgByStreamId[streamId];
                            final isCurrent = index == widget.currentIndex;
                            return TvFocusable(
                              onTap: () {
                                Navigator.pop(context);
                                widget.onChannelSelected(index, ch);
                              },
                              child: ListTile(
                                leading: Image.network(
                                  ch['stream_icon'] ?? '',
                                  width: 40,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.tv, color: Color(0xFF7C6E61)),
                                ),
                                title: Text(
                                  ch['name'] ?? '',
                                  style: TextStyle(
                                    color: isCurrent
                                        ? const Color(0xFFFF8A00)
                                        : const Color(0xFFF5F1EA),
                                  ),
                                ),
                                isThreeLine: program != null,
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (program != null) ...[
                                      Row(
                                        children: [
                                          const Icon(Icons.live_tv,
                                              size: 12, color: Colors.deepOrange),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              program.title,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  color: Colors.white70, fontSize: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
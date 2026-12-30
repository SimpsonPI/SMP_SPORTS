import 'package:flutter/material.dart';
import 'package:iptv_player_sports/core/utils/channel_filter.dart';
import 'package:iptv_player_sports/core/storage/history_service.dart';
import 'package:iptv_player_sports/core/widgets/hero_banner.dart';
import 'package:iptv_player_sports/services/xtream_service.dart';
import 'package:iptv_player_sports/features/home/models/home_item.dart';
import 'package:iptv_player_sports/features/home/widgets/now_on_tv_row.dart';
import 'package:iptv_player_sports/features/home/widgets/category_row.dart';
import 'package:iptv_player_sports/features/player/screens/player_screen.dart';
import 'package:iptv_player_sports/features/football/data/football_repository.dart';
import 'package:iptv_player_sports/features/football/data/football_models.dart';

class HomeScreen extends StatefulWidget {
  final String server;
  final String username;
  final String password;
  const HomeScreen({
    super.key,
    required this.server,
    required this.username,
    required this.password,
  });
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _history = HistoryService();

  List<Map<String, dynamic>> _categories = [];
  List<NowOnTvItem> _nowOnTv = [];
  List<HomeItem> _championshipHighlights = [];
  bool _loading = true;

  static const Map<String, String> _leagueLogos = {
    'Brasileirão Série A': 'assets/images/leagues/brasileirao.png',
    'Bundesliga': 'assets/images/leagues/bundesliga.png',
    'Champions League': 'assets/images/leagues/champions.png',
    'Europa League': 'assets/images/leagues/europa.png',
    'La Liga': 'assets/images/leagues/laliga.png',
    'Ligue 1': 'assets/images/leagues/ligue1.png',
    'Premier League': 'assets/images/leagues/premier.png',
    'Serie A': 'assets/images/leagues/seriea.png',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        XtreamService.getLiveCategories(
          server: widget.server,
          username: widget.username,
          password: widget.password,
        ),
        _history.getContinueWatching(),
        _history.getMyList(),
      ]);

      final liveCats = (results[0] as List)
          .map((category) => Map<String, dynamic>.from(category as Map))
          .where((cat) => ChannelFilter.isSportChannel(
                '',
                categoryName: (cat['category_name'] ?? '').toString(),
              ))
          .toList();

      if (!mounted) return;
      setState(() {
        _categories = liveCats;
        _loading = false;
      });
      // _loadHighlights(); // desligado (trava)
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      // _loadHighlights(); // desligado (trava)
    }
  }

  Future<void> _loadHighlights() async {
    try {
      final repo = FootballRepository(
        server: widget.server,
        username: widget.username,
        password: widget.password,
      );
      final byGroup = await repo.fetchMatches();
      final highlights = <HomeItem>[];
      final seen = <String>{};
      byGroup.forEach((group, matches) {
        if (matches.isEmpty) return;
        final m = matches.first;
        final league = m.groupName
            .replaceAll(RegExp(r'[^\w\sÀ-ÿ]'), ' ')
            .replaceAll('Hoje', '')
            .replaceAll('Próximos', '')
            .trim();
        if (league.isEmpty || seen.contains(league)) return;
        seen.add(league);
        highlights.add(HomeItem(
          id: league,
          title: league,
          subtitle: m.isLive ? 'AO VIVO' : m.time,
          imageUrl: _leagueLogos[league] ?? '',
          type: 'championship',
          streamUrl: null,
        ));
      });
      if (!mounted) return;
      setState(() => _championshipHighlights = highlights.take(4).toList());
    } catch (_) {}
  }

  void _openNowOnTv(NowOnTvItem item) {
    final streamId = item.streamId;
    if (streamId == null || streamId.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          channelName: item.channelName,
          server: widget.server,
          username: widget.username,
          password: widget.password,
          streamId: streamId,
          isLive: true,
        ),
      ),
    );
  }

  void _openCategory(Map<String, dynamic> cat) {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EAFB),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF9C6ADE)),
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  if (_championshipHighlights.isNotEmpty)
                    HeroBanner(
                      items: _championshipHighlights,
                      onPlay: (_) {},
                      onDetails: (_) {},
                    ),
                  if (_nowOnTv.isNotEmpty)
                    NowOnTvRow(
                      items: _nowOnTv,
                      onTap: _openNowOnTv,
                    ),
                  if (_categories.isNotEmpty)
                    CategoryRow(
                      categories: _categories,
                      onTap: _openCategory,
                    ),
                ],
              ),
      ),
    );
  }
}





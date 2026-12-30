import 'package:flutter/material.dart';
import 'package:iptv_player_sports/features/football/data/football_repository.dart';
import 'package:iptv_player_sports/features/football/data/football_models.dart';
import 'package:iptv_player_sports/features/football/data/espn_service.dart';
import 'package:iptv_player_sports/features/player/screens/player_screen.dart';
import 'package:iptv_player_sports/core/widgets/overscan_padding.dart';
import 'package:iptv_player_sports/core/widgets/tv_focusable.dart';
import 'package:flutter/services.dart';
import 'package:iptv_player_sports/core/utils/stream_url_builder.dart';

class FutebolHojeScreen extends StatefulWidget {
  final String server;
  final String username;
  final String password;
  const FutebolHojeScreen({
    super.key,
    required this.server,
    required this.username,
    required this.password,
  });
  @override
  State<FutebolHojeScreen> createState() => _FutebolHojeScreenState();
}

class _FutebolHojeScreenState extends State<FutebolHojeScreen> {
  Map<String, List<FootballMatch>> _matchesByGroup = {};
  bool _loading = true;
  String? _selectedLeague;

  static const Color orange = Color(0xFF9C6ADE);
  static const Color bg = Color(0xFFF3EAFB);
  static const Color panel = Color(0xFFFFFFFF);
  static const Color elevated = Color(0xFFEDE4FA);
  static const Color primaryText = Color(0xFF2D1B4E);
  static const Color secondaryText = Color(0xFF5A4A7A);
  static const Color disabledText = Color(0xFF8A7AAE);
  static const Color border = Color(0xFFD8C7F0);

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _copyStreamUrl(String streamId, String channelName) async {
    final url = await StreamUrlBuilder.buildLiveUrl(streamId);
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Link de $channelName copiado'),
        backgroundColor: const Color(0xFFEDE4FA),
      ),
    );
  }

  Future<void> _loadMatches() async {
    setState(() => _loading = true);
    try {
      final repo = FootballRepository(
        server: widget.server,
        username: widget.username,
        password: widget.password,
      );
      final results = await repo.fetchMatches();
      final deduped = <String, List<FootballMatch>>{};
      for (final entry in results.entries) {
        final byKey = <String, FootballMatch>{};
        for (final m in entry.value) {
          String normTeam(String v) => v
              .toLowerCase()
              .replaceAll(
                  RegExp(r'\b(cs|fc|cd|c\.d\.|cf|sc|ac|club|sporting|de|do|da)\b'), '')
              .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
              .trim();
          final key =
              '${normTeam(m.homeTeam ?? '')}|${normTeam(m.awayTeam ?? '')}';
          final existing = byKey[key];
          if (existing == null) {
            byKey[key] = m;
          } else {
            // MantÃ©m a versÃ£o que tem os escudos preenchidos
            final existingHasLogos = (existing.homeLogo ?? '').isNotEmpty &&
                (existing.awayLogo ?? '').isNotEmpty;
            final newHasLogos =
                (m.homeLogo ?? '').isNotEmpty && (m.awayLogo ?? '').isNotEmpty;
            if (newHasLogos && !existingHasLogos) {
              byKey[key] = m;
            } else if (newHasLogos == existingHasLogos &&
                m.channels.length > existing.channels.length) {
              byKey[key] = m;
            }
          }
        }
        deduped[entry.key] = byKey.values.toList();
      }
      if (!mounted) return;
      setState(() {
        _matchesByGroup = deduped;
        _selectedLeague = null;
        _loading = false;
      });
    } catch (e, stackTrace) {
      debugPrint('ERRO FUTEBOL: $e');
      debugPrint('STACK: $stackTrace');
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Erro ao carregar jogos: $e'),
            backgroundColor: Colors.red),
      );
    }
  }

  List<MapEntry<String, List<FootballMatch>>> get _visibleGroups {
    final entries = _matchesByGroup.entries.toList();
    final now = DateTime.now();

    bool isToday(FootballMatch m) {
      final d = m.matchDate;
      if (d == null) return false;
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }

    if (_selectedLeague == null) return entries;

    if (_selectedLeague == '__today__') {
      return entries
          .map((e) => MapEntry(e.key, e.value.where(isToday).toList()))
          .where((e) => e.value.isNotEmpty)
          .toList();
    }

    if (_selectedLeague == '__future__') {
      return entries
          .map((e) =>
              MapEntry(e.key, e.value.where((m) => !isToday(m)).toList()))
          .where((e) => e.value.isNotEmpty)
          .toList();
    }

    return entries.where((e) => e.key == _selectedLeague).toList();
  }

  void _assistir(String streamId, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          channelName: title,
          server: widget.server,
          username: widget.username,
          password: widget.password,
          streamId: streamId,
          isLive: true,
          liveMatches: _matchesByGroup.values
              .expand((list) => list)
              .where((m) => m.isLive || m.status == 'in')
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 700;
    return Scaffold(
      backgroundColor: bg,
      drawer: _buildChampionshipDrawer(context),
      body: SafeArea(
        top: true,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  Builder(
                    builder: (context) => IconButton(
                      icon: const Icon(Icons.menu, color: Color(0xFF2D1B4E)),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                  Container(width: 4, height: 20, color: orange),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'FUTEBOL AO VIVO',
                      style: TextStyle(
                        color: orange,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: OverscanPadding(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(color: orange))
                    : Row(
                        children: [
                          if (!isMobile) _buildLeagueSidebar(),
                          Expanded(child: _buildMatchList()),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeagueSidebar() {
    final todayGroups =
        _matchesByGroup.keys.where((k) => k.contains('â€¢ Hoje')).toList();
    final futureGroups =
        _matchesByGroup.keys.where((k) => !k.contains('â€¢ Hoje')).toList();

    final items = <Map<String, String?>>[
      {'label': 'Todos os campeonatos', 'value': null},
      {'label': 'Hoje', 'value': '__today__'},
      {'label': 'PrÃ³ximos dias', 'value': '__future__'},
      for (final g in todayGroups)
        {'label': g.split('â€¢').first.trim(), 'value': g},
    ];

    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: panel,
        border: Border(right: BorderSide(color: border, width: 1)),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];
          final value = item['value'];
          final selected = _selectedLeague == value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: TvFocusable(
              onTap: () => setState(() => _selectedLeague = value),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? orange.withValues(alpha: 0.18) : elevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected ? orange : border,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      value == '__today__'
                          ? Icons.today
                          : value == '__future__'
                              ? Icons.date_range
                              : Icons.emoji_events,
                      color: selected ? orange : secondaryText,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item['label']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? primaryText : secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMatchList() {
    final groups = _visibleGroups;
    if (groups.isEmpty) {
      return const Center(
        child: Text('Nenhum jogo encontrado.',
            style: TextStyle(color: secondaryText)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groups.length,
      itemBuilder: (_, gi) {
        final entry = groups[gi];
        final title = entry.key.contains('â€¢')
            ? entry.key.split('â€¢').first.trim()
            : entry.key;
        final matches = entry.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 6),
              child: Text(
                title,
                style: const TextStyle(
                  color: orange,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            for (final m in matches) _buildMatchRow(m),
          ],
        );
      },
    );
  }

  Widget _buildMatchRow(FootballMatch m) {
    final date = m.matchDate ?? DateTime.now();
    final dateStr =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TvFocusable(
        onTap: () {
          if (m.channels.isNotEmpty) {
            final ch = m.channels.first;
            final streamId = ch['stream_id']?.toString() ?? '';
            final name = ch['name']?.toString() ?? '';
            if (streamId.isNotEmpty) {
              _assistir(streamId, '${m.title} - $name');
            }
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: elevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border, width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  m.groupName.contains('â€¢')
                      ? m.groupName.split('â€¢').first.trim()
                      : m.groupName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: secondaryText,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                  flex: 3,
                  child: _teamRow(m.homeTeam ?? '', m.homeLogo,
                      reverse: true, date: m.matchDate)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      (m.isLive || m.status == 'post') &&
                              m.score != null &&
                              m.score!.isNotEmpty
                          ? m.score!
                          : m.time,
                      style: TextStyle(
                        color: m.isLive ? orange : primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      m.isLive ? 'AO VIVO' : dateStr,
                      style: TextStyle(
                        color:
                            m.isLive ? const Color(0xFFE53935) : secondaryText,
                        fontSize: 10,
                        fontWeight:
                            m.isLive ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                  flex: 3,
                  child: _teamRow(m.awayTeam ?? '', m.awayLogo,
                      date: m.matchDate)),
              if (m.channels.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: TvFocusable(
                    onTap: () => _showChannelsSheet(m),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: orange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: orange, width: 1),
                      ),
                      child: Text(
                        'Canais (${_uniqueChannels(m.channels).length})',
                        style:
                            const TextStyle(color: primaryText, fontSize: 10),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _teamRow(String name, String? logo,
      {bool reverse = false, DateTime? date, String? league}) {
    final children = [
      _teamLogo(name, logo, date: date, league: league),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: reverse ? TextAlign.right : TextAlign.left,
          style: const TextStyle(
            color: primaryText,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ];
    return Row(
      mainAxisAlignment:
          reverse ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: reverse ? children.reversed.toList() : children,
    );
  }

  Widget _teamLogo(String name, String? logo,
      {DateTime? date, String? league}) {
    if (logo != null && logo.isNotEmpty) {
      return Image.network(
        logo,
        width: 40,
        height: 40,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.shield, color: disabledText, size: 40),
      );
    }
    return FutureBuilder<String?>(
      future: _logoFromEspn(name, date ?? DateTime.now(), league),
      builder: (_, snap) {
        final url = snap.data;
        if (url != null && url.isNotEmpty) {
          return Image.network(
            url,
            width: 40,
            height: 40,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.shield, color: disabledText, size: 40),
          );
        }
        return const Icon(Icons.shield, color: disabledText, size: 40);
      },
    );
  }

  static final Map<String, String> _espnLogoCache = {};
  static final Set<String> _espnLeaguesTried = {};

  Future<String?> _logoFromEspn(
      String teamName, DateTime date, String? league) async {
    final key = teamName.toLowerCase().trim();
    if (_espnLogoCache.containsKey(key)) return _espnLogoCache[key];

    String norm(String s) => s
        .toLowerCase()
        .replaceAll(
            RegExp(r'\b(fc|cf|sc|ac|club|de|do|da|city|united|utd|hotspur)\b'),
            '')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();

    final target = norm(teamName);

    Future<String?> fromStandings(String leagueName) async {
      try {
        final standings = await EspnService.fetchStandings(leagueName);
        for (final row in standings) {
          final name = norm(row['team']?.toString() ?? '');
          final logo = row['logo']?.toString() ?? '';
          if (name == target && logo.isNotEmpty) {
            _espnLogoCache[key] = logo;
            return logo;
          }
        }
      } catch (_) {}
      return null;
    }

    try {
      // 1) Standings da liga do jogo
      if (league != null && league.isNotEmpty) {
        final leagueName =
            league.contains('â€¢') ? league.split('â€¢').first.trim() : league;
        final found = await fromStandings(leagueName);
        if (found != null) return found;
      }

      // 2) Standings das demais ligas (uma vez por liga)
      for (final leagueName in EspnMatch.leagueSlugs.keys) {
        if (_espnLeaguesTried.contains(leagueName)) continue;
        _espnLeaguesTried.add(leagueName);
        final found = await fromStandings(leagueName);
        if (found != null) return found;
      }

      // 3) Fallback: jogos da data
      final matches = await EspnService.fetchMatchesForDate(date);
      for (final em in matches) {
        if (norm(em.homeTeam ?? '') == target &&
            (em.homeLogo ?? '').isNotEmpty) {
          _espnLogoCache[key] = em.homeLogo!;
          return em.homeLogo;
        }
        if (norm(em.awayTeam ?? '') == target &&
            (em.awayLogo ?? '').isNotEmpty) {
          _espnLogoCache[key] = em.awayLogo!;
          return em.awayLogo;
        }
      }
    } catch (_) {}
    return null;
  }

  List<Map<String, dynamic>> _uniqueChannels(List<Map<String, dynamic>> list) {
    final seen = <String>{};
    final out = <Map<String, dynamic>>[];
    for (final ch in list) {
      final name = ch['name']?.toString() ?? '';
      final key = name
          .toLowerCase()
          .replaceAll(RegExp(r'\b(fhd|hd|sd|4k|uhd|h265|hevc|\[.*?\])\b'), '')
          .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
          .trim();
      if (seen.add(key)) out.add(ch);
    }
    return out;
  }

  void _showChannelsSheet(FootballMatch m) {
    final unique = _uniqueChannels(m.channels);
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Canais - ${m.title}',
                style: const TextStyle(
                  color: primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            for (final ch in unique)
              ListTile(
                leading: const Icon(Icons.play_circle_outline, color: orange),
                title: Text(
                  ch['name']?.toString() ?? '',
                  style: const TextStyle(color: primaryText),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.copy, color: secondaryText, size: 18),
                  onPressed: () {
                    final streamId = ch['stream_id']?.toString() ?? '';
                    final name = ch['name']?.toString() ?? '';
                    _copyStreamUrl(streamId, name);
                  },
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  final streamId = ch['stream_id']?.toString() ?? '';
                  final name = ch['name']?.toString() ?? '';
                  _assistir(streamId, '${m.title} - $name');
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChampionshipDrawer(BuildContext context) {
    final groups = _matchesByGroup.keys.toList();
    return Drawer(
      backgroundColor: panel,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Campeonatos',
                style: TextStyle(
                  color: primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(color: border),
            Expanded(
              child: ListView.builder(
                itemCount: groups.length + 1,
                itemBuilder: (context, index) {
                  final isAll = index == 0;
                  final league = isAll ? null : groups[index - 1];
                  final selected = _selectedLeague == league;
                  return ListTile(
                    leading: Icon(
                      isAll ? Icons.sports_soccer : Icons.emoji_events,
                      color: selected ? orange : secondaryText,
                    ),
                    title: Text(
                      isAll ? 'Todos os campeonatos' : league!,
                      style: TextStyle(
                        color: selected ? primaryText : secondaryText,
                        fontSize: 13,
                      ),
                    ),
                    selected: selected,
                    selectedTileColor: orange.withValues(alpha: 0.15),
                    onTap: () {
                      setState(() => _selectedLeague = league);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _weekday(DateTime d) {
    const days = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'SÃ¡b', 'Dom'];
    return days[d.weekday - 1];
  }
}






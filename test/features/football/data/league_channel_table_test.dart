import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_player_sports/features/football/data/league_channel_table.dart';

void main() {
  test('returns league and known-team fallback candidates', () {
    expect(
      LeagueChannelTable.fallbackFor(
        league: 'La Liga',
        homeTeam: 'FC Barcelona',
        awayTeam: 'Real Madrid',
      ),
      ['CazÃ©TV', 'SportyNet'],
    );
    expect(
      LeagueChannelTable.fallbackFor(
        league: 'BrasileirÃ£o',
        homeTeam: 'Flamengo',
        awayTeam: 'Palmeiras',
      ),
      ['Premiere', 'Globo', 'SporTV'],
    );
  });

  test('uses team fallback for an unlisted league', () {
    expect(
      LeagueChannelTable.fallbackFor(
        league: 'Liga desconhecida',
        homeTeam: 'Flamengo',
        awayTeam: '',
      ),
      ['Premiere', 'Globo'],
    );
  });
}


import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_player_sports/features/football/data/channel_matcher.dart';

void main() {
  test('matches channel variants and deduplicates by stream id', () {
    final result = ChannelMatcher.match(
      iptvChannels: [
        {'stream_id': 'caze-hd', 'name': 'CazÃ© TV HD'},
        {'stream_id': 'caze-fhd', 'name': 'CazeTV FHD'},
        {'stream_id': 'caze-one', 'name': 'CazÃ©TV 1'},
        {'stream_id': 'sportynet', 'name': 'SportyNet HD'},
        {'stream_id': 'duplicate', 'name': 'ESPN HD'},
        {'stream_id': 'duplicate', 'name': 'ESPN FHD'},
      ],
      candidates: ['CazÃ©TV', 'SportyNet', 'ESPN', 'Paramount+'],
    );

    expect(result.matched.map((channel) => channel['stream_id']), [
      'caze-hd',
      'caze-fhd',
      'caze-one',
      'sportynet',
      'duplicate',
    ]);
    expect(result.unmatched, ['Paramount+']);
  });

  test('allows a small edit distance after normalization', () {
    final result = ChannelMatcher.match(
      iptvChannels: [
        {'stream_id': '1', 'name': 'SportyNett'},
      ],
      candidates: ['SportyNet'],
    );

    expect(result.matched, hasLength(1));
    expect(result.unmatched, isEmpty);
  });

  test('does not match candidates to unnamed grade channels', () {
    final result = ChannelMatcher.match(
      iptvChannels: [
        {'stream_id': '1', 'name': ''},
      ],
      candidates: ['ESPN'],
    );

    expect(result.matched, isEmpty);
    expect(result.unmatched, ['ESPN']);
  });
}


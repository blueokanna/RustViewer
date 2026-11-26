import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/models/peer_model.dart';
import 'package:rustviewer/models/platform_model.dart';

void main() {
  test(
    'online events update duplicate devices and survive a list reload',
    () async {
      final model = Peers(
        name: 'peer status test',
        getInitPeers: null,
        loadEvent: 'load test peers',
      );
      addTearDown(model.dispose);
      var notifications = 0;
      model.addListener(() => notifications++);

      Future<void> load(String json) async {
        await platformFFI.tryHandle({
          'name': model.loadEvent,
          'peers': json,
          'ids': '',
        });
      }

      Future<void> update(Map<String, String> status) async {
        await platformFFI.tryHandle({
          'name': 'callback_query_onlines',
          ...status,
        });
      }

      await load('[{"id":"2"},{"id":"1"},{"id":"2"}]');
      await update({'onlines': '2,1,2', 'offlines': '1'});
      expect(model.peers.map((p) => p.online), [true, false, true]);
      expect(model.event, UpdateEvent.online);
      await update({'onlines': '2,absent'});
      expect(notifications, 2);

      await load('[{"id":"1"},{"id":"2"}]');
      expect(model.peers.map((p) => p.online), [false, true]);
      expect(model.restPeerIds, isEmpty);
      await update({'offlines': '2'});
      expect(model.peers.every((p) => !p.online), isTrue);
      expect(notifications, 4);
    },
  );
}

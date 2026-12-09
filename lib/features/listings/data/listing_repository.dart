import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import '../domain/listing.dart';
class ListingRepository {
  Stream<List<Listing>> watch() async* {
    const url = String.fromEnvironment('SAKANY_DATABASE_URL', defaultValue: 'https://sakany-2341e-default-rtdb.firebaseio.com/');
    if (url.isEmpty) throw StateError('SAKANY_DATABASE_URL is required');
    final database = FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: url);
    yield* database.ref('publicProperties').onValue.map((event) {
      final items = <Listing>[];
      for (final child in event.snapshot.children) {
        final value = child.value;
        if (value is Map && child.key != null) {
          try { items.add(Listing.fromMap(child.key!, value)); } on TypeError { continue; }
        }
      }
      items.sort((a,b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }
}

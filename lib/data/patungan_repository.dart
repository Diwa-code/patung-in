import 'package:sqflite/sqflite.dart';

import '../models/event_summary.dart';
import '../models/order_item.dart';
import '../models/participant.dart';
import 'local_database.dart';

class PatunganRepository {
  PatunganRepository._();

  static final instance = PatunganRepository._();

  Future<int> createEvent({
    required String name,
    required List<Participant> participants,
  }) async {
    final database = await LocalDatabase.instance;
    return database.transaction((transaction) async {
      final eventId = await transaction.insert('events', {
        'name': name,
        'created_at': DateTime.now().toIso8601String(),
      });
      for (final participant in participants) {
        await transaction.insert('participants', {
          'event_id': eventId,
          'name': participant.name,
          'is_host': participant.host ? 1 : 0,
          'description': participant.description,
        });
      }
      return eventId;
    });
  }

  Future<List<Participant>> getParticipants(int eventId) async {
    final database = await LocalDatabase.instance;
    final rows = await database.query(
      'participants',
      where: 'event_id = ?',
      whereArgs: [eventId],
      orderBy: 'id',
    );
    return rows
        .map(
          (row) => Participant(
            row['name']! as String,
            host: row['is_host'] == 1,
            description: row['description']! as String,
          ),
        )
        .toList();
  }

  Future<List<OrderItem>> getOrderItems(int eventId) async {
    final database = await LocalDatabase.instance;
    final itemRows = await database.query(
      'order_items',
      where: 'event_id = ?',
      whereArgs: [eventId],
      orderBy: 'id DESC',
    );
    final items = <OrderItem>[];
    for (final row in itemRows) {
      final participantRows = await database.rawQuery(
        '''
        SELECT participants.name
        FROM order_item_participants
        JOIN participants ON participants.id = order_item_participants.participant_id
        WHERE order_item_participants.order_item_id = ?
        ORDER BY participants.id
        ''',
        [row['id']],
      );
      final people = participantRows
          .map((participant) => participant['name']! as String)
          .toList();
      items.add(
        OrderItem(
          id: row['id']! as int,
          name: row['name']! as String,
          price: row['price']! as int,
          people: people,
          private: row['is_private'] == 1,
        ),
      );
    }
    return items;
  }

  Future<void> addOrderItem(int eventId, OrderItem item) async {
    if (item.people.isEmpty) {
      throw ArgumentError.value(item.people, 'people', 'Must not be empty.');
    }
    final database = await LocalDatabase.instance;
    await database.transaction((transaction) async {
      final itemId = await transaction.insert('order_items', {
        'event_id': eventId,
        'name': item.name,
        'price': item.price,
        'is_private': item.private ? 1 : 0,
      });
      for (final name in item.people) {
        final rows = await transaction.query(
          'participants',
          columns: ['id'],
          where: 'event_id = ? AND name = ?',
          whereArgs: [eventId, name],
          limit: 1,
        );
        if (rows.isEmpty) {
          throw StateError(
            'Participant "$name" does not belong to event $eventId.',
          );
        }
        await transaction.insert('order_item_participants', {
          'order_item_id': itemId,
          'participant_id': rows.single['id'],
        });
      }
    });
  }

  Future<void> removeOrderItem(int itemId) async {
    final database = await LocalDatabase.instance;
    await database.delete('order_items', where: 'id = ?', whereArgs: [itemId]);
  }

  Future<void> savePayments(int eventId, Map<String, int> amounts) async {
    final database = await LocalDatabase.instance;
    await database.transaction((transaction) async {
      for (final entry in amounts.entries) {
        final rows = await transaction.query(
          'participants',
          columns: ['id'],
          where: 'event_id = ? AND name = ?',
          whereArgs: [eventId, entry.key],
          limit: 1,
        );
        if (rows.isEmpty) {
          throw StateError(
            'Participant "${entry.key}" does not belong to event $eventId.',
          );
        }
        await transaction.insert('payments', {
          'event_id': eventId,
          'participant_id': rows.single['id'],
          'amount': entry.value,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<Map<String, int>> getPayments(int eventId) async {
    final database = await LocalDatabase.instance;
    final rows = await database.rawQuery(
      '''
      SELECT participants.name, payments.amount
      FROM payments
      JOIN participants ON participants.id = payments.participant_id
      WHERE payments.event_id = ?
      ''',
      [eventId],
    );
    return {
      for (final row in rows) row['name']! as String: row['amount']! as int,
    };
  }

  Future<List<EventSummary>> getEvents() async {
    final database = await LocalDatabase.instance;
    final rows = await database.rawQuery('''
      SELECT
        events.id,
        events.name,
        events.created_at,
        (SELECT COUNT(*) FROM participants WHERE participants.event_id = events.id) AS participant_count,
        (SELECT COUNT(*) FROM order_items WHERE order_items.event_id = events.id) AS item_count,
        COALESCE((SELECT SUM(price) FROM order_items WHERE order_items.event_id = events.id), 0) AS subtotal,
        COALESCE((SELECT SUM(amount) FROM payments WHERE payments.event_id = events.id), 0) AS paid_amount
      FROM events
      ORDER BY events.id DESC
    ''');
    return rows
        .map(
          (row) => EventSummary(
            id: row['id']! as int,
            name: row['name']! as String,
            createdAt: DateTime.parse(row['created_at']! as String),
            participantCount: row['participant_count']! as int,
            itemCount: row['item_count']! as int,
            subtotal: row['subtotal']! as int,
            paidAmount: row['paid_amount']! as int,
          ),
        )
        .toList();
  }

  Future<void> deleteEvent(int eventId) async {
    final database = await LocalDatabase.instance;
    await database.delete('events', where: 'id = ?', whereArgs: [eventId]);
  }
}

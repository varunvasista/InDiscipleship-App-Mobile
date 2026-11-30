import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityEvent {
  final String id;
  final String title;
  final DateTime eventDateTime;
  final String registrationLink;
  final double? price;
  final String? imageUrl;
  final String? location;
  final String? notes;

  const CommunityEvent({
    required this.id,
    required this.title,
    required this.eventDateTime,
    required this.registrationLink,
    this.price,
    this.imageUrl,
    this.location,
    this.notes,
  });

  factory CommunityEvent.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final rawDate = data['eventDateTime'];
    final eventDateTime = switch (rawDate) {
      Timestamp value => value.toDate(),
      DateTime value => value,
      String value => DateTime.parse(value),
      _ => throw FormatException(
          'Event ${document.id} has no valid eventDateTime.',
        ),
    };
    final rawPrice = data['price'];
    final price = switch (rawPrice) {
      null => null,
      num value => value.toDouble(),
      String value when value.trim().toLowerCase() == 'free' => 0.0,
      String value => double.tryParse(
            value.trim().replaceAll(',', '').replaceAll(r'$', ''),
          ) ??
          (throw FormatException(
            'Event ${document.id} has an invalid price.',
          )),
      _ => throw FormatException('Event ${document.id} has an invalid price.'),
    };
    if (price != null && price < 0) {
      throw FormatException('Event ${document.id} has a negative price.');
    }

    return CommunityEvent(
      id: document.id,
      title: data['title'] as String? ?? '',
      eventDateTime: eventDateTime,
      registrationLink: data['registrationLink'] as String? ?? '',
      price: price,
      imageUrl: data['imageUrl'] as String?,
      location: data['location'] as String?,
      notes: data['notes'] as String?,
    );
  }
}

List<CommunityEvent> filterUpcomingEvents(
  Iterable<CommunityEvent> events, {
  required DateTime now,
}) {
  final end = now.add(const Duration(days: 10));
  return events
      .where((event) =>
          !event.eventDateTime.isBefore(now) &&
          event.eventDateTime.isBefore(end))
      .toList()
    ..sort((a, b) => a.eventDateTime.compareTo(b.eventDateTime));
}

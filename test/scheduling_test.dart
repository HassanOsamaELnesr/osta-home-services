import 'package:flutter_test/flutter_test.dart';
import 'package:osta/core/config.dart';
import 'package:osta/data/models.dart';
import 'package:osta/data/scheduling.dart';

void main() {
  const service = ProService(
    id: 'leak',
    title: 'Fix a leak',
    titleAr: 'إصلاح تسريب',
    fromPrice: 250,
    durationMin: 60,
  );

  test('quote adds the visit and booking fees to the starting price', () {
    final q = quoteFor(service);
    expect(q.service, 250);
    expect(q.visitFee, AppConfig.visitFee);
    expect(q.serviceFee, AppConfig.serviceFee);
    expect(q.total, 250 + AppConfig.visitFee + AppConfig.serviceFee);
  });

  test('upcomingDays starts today at midnight and is consecutive', () {
    final days = upcomingDays(DateTime(2026, 12, 30, 18, 45), count: 4);
    expect(days.first, DateTime(2026, 12, 30));
    expect(days.last, DateTime(2027, 1, 2));
  });

  group('isSlotAvailable', () {
    final now = DateTime(2026, 12, 3, 12, 30);

    test('rejects slots starting within the next hour or in the past', () {
      for (final s in ['09:00', '11:00', '13:00']) {
        expect(
          isSlotAvailable(
              proId: 'x', day: DateTime(2026, 12, 3), slot: s, now: now),
          isFalse,
          reason: s,
        );
      }
    });

    test('rejects slots that are already taken', () {
      final day = DateTime(2026, 12, 5);
      final free = kDailySlots.firstWhere(
          (s) => isSlotAvailable(proId: 'p1', day: day, slot: s, now: now));
      expect(
        isSlotAvailable(
          proId: 'p1',
          day: day,
          slot: free,
          now: now,
          taken: {slotKey(day, free)},
        ),
        isFalse,
      );
    });

    test('is deterministic and leaves most future slots open', () {
      final day = DateTime(2026, 12, 6);
      final a = kDailySlots
          .where(
              (s) => isSlotAvailable(proId: 'p-1', day: day, slot: s, now: now))
          .toList();
      final b = kDailySlots
          .where(
              (s) => isSlotAvailable(proId: 'p-1', day: day, slot: s, now: now))
          .toList();
      expect(a, b);
      expect(a.length, greaterThanOrEqualTo(3));
    });
  });

  test('booking status steps and flags', () {
    expect(BookingStatus.requested.step, 0);
    expect(BookingStatus.completed.step, 4);
    expect(BookingStatus.cancelled.isActive, isFalse);
    expect(BookingStatus.onTheWay.isActive, isTrue);
  });

  test('booking round-trips through a map', () {
    final b = Booking(
      id: 'b1',
      userId: 'u1',
      proId: 'p1',
      proName: 'A',
      proNameAr: 'أ',
      category: ServiceCategory.ac,
      serviceTitle: 'S',
      serviceTitleAr: 'س',
      estimate: 365,
      day: DateTime(2026, 12, 4),
      slot: '11:00',
      address: 'Somewhere',
      notes: 'n',
      status: BookingStatus.onTheWay,
      createdAt: DateTime(2026, 12, 1),
    );
    final back = Booking.fromMap('b1', Map<String, dynamic>.from(b.toMap()));
    expect(back.status, BookingStatus.onTheWay);
    expect(back.category, ServiceCategory.ac);
    expect(back.startsAt, DateTime(2026, 12, 4, 11));
    expect(back.canCancel, isFalse);
  });
}

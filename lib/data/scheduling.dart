import '../core/config.dart';
import 'models.dart';

/// Two-hour arrival windows offered every day.
const List<String> kDailySlots = [
  '09:00',
  '11:00',
  '13:00',
  '15:00',
  '17:00',
  '19:00',
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// The next [count] bookable days starting today.
List<DateTime> upcomingDays(DateTime now, {int count = 14}) {
  final start = dateOnly(now);
  return List.generate(
      count, (i) => DateTime(start.year, start.month, start.day + i));
}

/// Upfront estimate for a service.
Quote quoteFor(ProService service) => Quote(
      service: service.fromPrice,
      visitFee: AppConfig.visitFee,
      serviceFee: AppConfig.serviceFee,
    );

/// Whether [slot] on [day] can still be booked with [proId].
///
/// A slot is unavailable when it starts less than one hour from [now], or when
/// the pro is already busy (deterministic per pro and day so the demo is
/// stable, and real bookings in [taken] are respected).
bool isSlotAvailable({
  required String proId,
  required DateTime day,
  required String slot,
  required DateTime now,
  Set<String> taken = const {},
}) {
  final parts = slot.split(':');
  final start = DateTime(
      day.year, day.month, day.day, int.parse(parts[0]), int.parse(parts[1]));
  if (start.isBefore(now.add(const Duration(hours: 1)))) return false;
  if (taken.contains(slotKey(day, slot))) return false;
  final seed = proId.codeUnits.fold<int>(0, (a, b) => a + b) +
      day.day * 7 +
      day.month * 31 +
      kDailySlots.indexOf(slot) * 13;
  return seed % 5 != 0;
}

String slotKey(DateTime day, String slot) =>
    '${day.year}-${day.month}-${day.day}@$slot';

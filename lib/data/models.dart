import 'package:flutter/widgets.dart';

/// The six service categories offered at launch.
enum ServiceCategory { plumbing, electrical, cleaning, ac, carpentry, painting }

ServiceCategory categoryFromName(String name) => ServiceCategory.values
    .firstWhere((c) => c.name == name, orElse: () => ServiceCategory.plumbing);

enum BookingStatus {
  requested,
  confirmed,
  onTheWay,
  inProgress,
  completed,
  cancelled;

  bool get isActive =>
      this != BookingStatus.completed && this != BookingStatus.cancelled;

  /// Position on the five-step timeline (cancelled has none).
  int get step => switch (this) {
        BookingStatus.requested => 0,
        BookingStatus.confirmed => 1,
        BookingStatus.onTheWay => 2,
        BookingStatus.inProgress => 3,
        BookingStatus.completed => 4,
        BookingStatus.cancelled => -1,
      };
}

BookingStatus statusFromName(String name) => BookingStatus.values
    .firstWhere((s) => s.name == name, orElse: () => BookingStatus.requested);

@immutable
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone = '',
  });

  final String uid;
  final String name;
  final String email;
  final String phone;

  String get firstName => name.trim().split(' ').first;
}

@immutable
class ProService {
  const ProService({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.fromPrice,
    required this.durationMin,
  });

  final String id;
  final String title;
  final String titleAr;
  final int fromPrice;
  final int durationMin;

  String localTitle(bool ar) => ar ? titleAr : title;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'titleAr': titleAr,
        'fromPrice': fromPrice,
        'durationMin': durationMin,
      };

  factory ProService.fromMap(Map<String, dynamic> m) => ProService(
        id: m['id'] as String,
        title: m['title'] as String,
        titleAr: m['titleAr'] as String,
        fromPrice: (m['fromPrice'] as num).toInt(),
        durationMin: (m['durationMin'] as num).toInt(),
      );
}

@immutable
class Pro {
  const Pro({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.category,
    required this.rating,
    required this.reviewCount,
    required this.jobsDone,
    required this.hourlyRate,
    required this.yearsExperience,
    required this.distanceKm,
    required this.availableToday,
    required this.verified,
    required this.bio,
    required this.bioAr,
    required this.area,
    required this.areaAr,
    required this.responseMinutes,
    required this.services,
    this.topPro = false,
  });

  final String id;
  final String name;
  final String nameAr;
  final ServiceCategory category;
  final double rating;
  final int reviewCount;
  final int jobsDone;
  final int hourlyRate;
  final int yearsExperience;
  final double distanceKm;
  final bool availableToday;
  final bool verified;
  final String bio;
  final String bioAr;
  final String area;
  final String areaAr;
  final int responseMinutes;
  final List<ProService> services;
  final bool topPro;

  String localName(bool ar) => ar ? nameAr : name;
  String localBio(bool ar) => ar ? bioAr : bio;
  String localArea(bool ar) => ar ? areaAr : area;

  String initials(bool ar) {
    final parts = localName(ar).trim().split(RegExp(r'\s+'));
    // Arabic letters join, so two initials read as a word: use one.
    if (ar || parts.length == 1) return parts.first.characters.first;
    return '${parts[0].characters.first}${parts[1].characters.first}';
  }

  int get startingPrice => services.isEmpty
      ? hourlyRate
      : services.map((s) => s.fromPrice).reduce((a, b) => a < b ? a : b);

  Map<String, Object?> toMap() => {
        'name': name,
        'nameAr': nameAr,
        'category': category.name,
        'rating': rating,
        'reviewCount': reviewCount,
        'jobsDone': jobsDone,
        'hourlyRate': hourlyRate,
        'yearsExperience': yearsExperience,
        'distanceKm': distanceKm,
        'availableToday': availableToday,
        'verified': verified,
        'bio': bio,
        'bioAr': bioAr,
        'area': area,
        'areaAr': areaAr,
        'responseMinutes': responseMinutes,
        'topPro': topPro,
        'services': services.map((s) => s.toMap()).toList(),
      };

  factory Pro.fromMap(String id, Map<String, dynamic> m) => Pro(
        id: id,
        name: m['name'] as String,
        nameAr: m['nameAr'] as String,
        category: categoryFromName(m['category'] as String),
        rating: (m['rating'] as num).toDouble(),
        reviewCount: (m['reviewCount'] as num).toInt(),
        jobsDone: (m['jobsDone'] as num).toInt(),
        hourlyRate: (m['hourlyRate'] as num).toInt(),
        yearsExperience: (m['yearsExperience'] as num).toInt(),
        distanceKm: (m['distanceKm'] as num).toDouble(),
        availableToday: m['availableToday'] as bool? ?? false,
        verified: m['verified'] as bool? ?? false,
        bio: m['bio'] as String? ?? '',
        bioAr: m['bioAr'] as String? ?? '',
        area: m['area'] as String? ?? '',
        areaAr: m['areaAr'] as String? ?? '',
        responseMinutes: (m['responseMinutes'] as num?)?.toInt() ?? 30,
        topPro: m['topPro'] as bool? ?? false,
        services: ((m['services'] as List<dynamic>?) ?? const [])
            .map((e) => ProService.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

@immutable
class Review {
  const Review({
    required this.id,
    required this.proId,
    required this.author,
    required this.rating,
    required this.comment,
    required this.date,
    this.tags = const [],
  });

  final String id;
  final String proId;
  final String author;
  final int rating;
  final String comment;
  final DateTime date;
  final List<String> tags;

  Map<String, Object?> toMap() => {
        'proId': proId,
        'author': author,
        'rating': rating,
        'comment': comment,
        'date': date.toIso8601String(),
        'tags': tags,
      };

  factory Review.fromMap(String id, Map<String, dynamic> m) => Review(
        id: id,
        proId: m['proId'] as String,
        author: m['author'] as String,
        rating: (m['rating'] as num).toInt(),
        comment: m['comment'] as String? ?? '',
        date: DateTime.parse(m['date'] as String),
        tags: ((m['tags'] as List<dynamic>?) ?? const [])
            .map((e) => e as String)
            .toList(),
      );
}

@immutable
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.line,
  });

  final String id;
  final String label;
  final String line;
}

@immutable
class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.proId,
    required this.proName,
    required this.proNameAr,
    required this.category,
    required this.serviceTitle,
    required this.serviceTitleAr,
    required this.estimate,
    required this.day,
    required this.slot,
    required this.address,
    required this.notes,
    required this.status,
    required this.createdAt,
    this.rating,
  });

  final String id;
  final String userId;
  final String proId;
  final String proName;
  final String proNameAr;
  final ServiceCategory category;
  final String serviceTitle;
  final String serviceTitleAr;
  final int estimate;

  /// Calendar day of the visit (time part ignored).
  final DateTime day;

  /// Start of the two-hour arrival window, e.g. `"11:00"`.
  final String slot;
  final String address;
  final String notes;
  final BookingStatus status;
  final DateTime createdAt;
  final int? rating;

  String localProName(bool ar) => ar ? proNameAr : proName;
  String localService(bool ar) => ar ? serviceTitleAr : serviceTitle;

  bool get canCancel =>
      status == BookingStatus.requested || status == BookingStatus.confirmed;
  bool get canRate => status == BookingStatus.completed && rating == null;

  DateTime get startsAt {
    final parts = slot.split(':');
    return DateTime(
        day.year, day.month, day.day, int.parse(parts[0]), int.parse(parts[1]));
  }

  Booking copyWith({BookingStatus? status, int? rating}) => Booking(
        id: id,
        userId: userId,
        proId: proId,
        proName: proName,
        proNameAr: proNameAr,
        category: category,
        serviceTitle: serviceTitle,
        serviceTitleAr: serviceTitleAr,
        estimate: estimate,
        day: day,
        slot: slot,
        address: address,
        notes: notes,
        status: status ?? this.status,
        createdAt: createdAt,
        rating: rating ?? this.rating,
      );

  Map<String, Object?> toMap() => {
        'userId': userId,
        'proId': proId,
        'proName': proName,
        'proNameAr': proNameAr,
        'category': category.name,
        'serviceTitle': serviceTitle,
        'serviceTitleAr': serviceTitleAr,
        'estimate': estimate,
        'day': day.toIso8601String(),
        'slot': slot,
        'address': address,
        'notes': notes,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'rating': rating,
      };

  factory Booking.fromMap(String id, Map<String, dynamic> m) => Booking(
        id: id,
        userId: m['userId'] as String,
        proId: m['proId'] as String,
        proName: m['proName'] as String,
        proNameAr: m['proNameAr'] as String,
        category: categoryFromName(m['category'] as String),
        serviceTitle: m['serviceTitle'] as String,
        serviceTitleAr: m['serviceTitleAr'] as String,
        estimate: (m['estimate'] as num).toInt(),
        day: DateTime.parse(m['day'] as String),
        slot: m['slot'] as String,
        address: m['address'] as String? ?? '',
        notes: m['notes'] as String? ?? '',
        status: statusFromName(m['status'] as String),
        createdAt: DateTime.parse(m['createdAt'] as String),
        rating: (m['rating'] as num?)?.toInt(),
      );
}

/// What the customer sees before confirming: no surprises.
@immutable
class Quote {
  const Quote({
    required this.service,
    required this.visitFee,
    required this.serviceFee,
  });

  final int service;
  final int visitFee;
  final int serviceFee;

  int get total => service + visitFee + serviceFee;
}

/// Request to create a booking.
@immutable
class BookingRequest {
  const BookingRequest({
    required this.pro,
    required this.service,
    required this.day,
    required this.slot,
    required this.address,
    this.notes = '',
  });

  final Pro pro;
  final ProService service;
  final DateTime day;
  final String slot;
  final String address;
  final String notes;
}

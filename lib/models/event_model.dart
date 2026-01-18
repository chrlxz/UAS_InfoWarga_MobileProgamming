class Event {
  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.location,
    required this.author,
    required this.category,
    required this.attendees,
    required this.isPublished,
    required this.status,
    required this.createdAt,
    this.image,
    this.maxCapacity,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: (json['_id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      image: json['image'] as String?,
      startDate: DateTime.parse((json['startDate'] as String?) ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse((json['endDate'] as String?) ?? DateTime.now().toIso8601String()),
      location: (json['location'] as String?) ?? '',
      author: (json['author'] as Map<String, dynamic>?) ?? {},
      category: (json['category'] as String?) ?? '',
      attendees: (json['attendees'] as List<dynamic>?) ?? [],
      maxCapacity: json['maxCapacity'] as int?,
      isPublished: (json['isPublished'] as bool?) ?? true,
      status: (json['status'] as String?) ?? 'upcoming',
      createdAt: DateTime.parse((json['createdAt'] as String?) ?? DateTime.now().toIso8601String()),
    );
  }

  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String location;
  final Map<String, dynamic> author;
  final String category;
  final List<dynamic> attendees;
  final bool isPublished;
  final String status;
  final DateTime createdAt;
  final String? image;
  final int? maxCapacity;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'location': location,
      'author': author,
      'category': category,
      'attendees': attendees,
      'maxCapacity': maxCapacity,
      'isPublished': isPublished,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

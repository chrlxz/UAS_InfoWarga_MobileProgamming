class Announcement {
  Announcement({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.author,
    required this.category,
    required this.isPinned,
    required this.isPublished,
    required this.views,
    required this.createdAt,
    required this.updatedAt,
    this.image,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: (json['_id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      image: json['image'] as String?,
      author: (json['author'] as Map<String, dynamic>?) ?? {},
      category: (json['category'] as String?) ?? '',
      isPinned: (json['isPinned'] as bool?) ?? false,
      isPublished: (json['isPublished'] as bool?) ?? true,
      views: (json['views'] as int?) ?? 0,
      createdAt: DateTime.parse((json['createdAt'] as String?) ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse((json['updatedAt'] as String?) ?? DateTime.now().toIso8601String()),
    );
  }

  final String id;
  final String title;
  final String description;
  final String content;
  final Map<String, dynamic> author;
  final String category;
  final bool isPinned;
  final bool isPublished;
  final int views;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? image;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'content': content,
      'image': image,
      'author': author,
      'category': category,
      'isPinned': isPinned,
      'isPublished': isPublished,
      'views': views,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

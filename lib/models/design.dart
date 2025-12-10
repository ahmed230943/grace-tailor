class Design {
  final int? id;
  final String title;
  final String? photo;
  final double price;
  final DateTime createdAt;

  Design({
    this.id,
    required this.title,
    this.photo,
    required this.price,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'photo': photo,
      'price': price,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Design.fromMap(Map<String, dynamic> map) {
    return Design(
      id: map['id'] as int?,
      title: map['title'] as String,
      photo: map['photo'] as String?,
      price: (map['price'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Design copyWith({
    int? id,
    String? title,
    String? photo,
    double? price,
    DateTime? createdAt,
  }) {
    return Design(
      id: id ?? this.id,
      title: title ?? this.title,
      photo: photo ?? this.photo,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}


class Tailor {
  final int? id;
  final String name;
  final String? photo;
  final String description;

  Tailor({
    this.id,
    required this.name,
    this.photo,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'photo': photo,
      'description': description,
    };
  }

  factory Tailor.fromMap(Map<String, dynamic> map) {
    return Tailor(
      id: map['id'] as int?,
      name: map['name'] as String,
      photo: map['photo'] as String?,
      description: map['description'] as String,
    );
  }

  Tailor copyWith({
    int? id,
    String? name,
    String? photo,
    String? description,
  }) {
    return Tailor(
      id: id ?? this.id,
      name: name ?? this.name,
      photo: photo ?? this.photo,
      description: description ?? this.description,
    );
  }
}


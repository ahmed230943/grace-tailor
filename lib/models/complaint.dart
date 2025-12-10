class Complaint {
  final int? id;
  final String customerName;
  final String message;
  final String? reply;
  final DateTime createdAt;
  final bool isResolved;

  Complaint({
    this.id,
    required this.customerName,
    required this.message,
    this.reply,
    DateTime? createdAt,
    this.isResolved = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'message': message,
      'reply': reply,
      'createdAt': createdAt.toIso8601String(),
      'isResolved': isResolved ? 1 : 0,
    };
  }

  factory Complaint.fromMap(Map<String, dynamic> map) {
    return Complaint(
      id: map['id'] as int?,
      customerName: map['customerName'] as String,
      message: map['message'] as String,
      reply: map['reply'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isResolved: (map['isResolved'] as int) == 1,
    );
  }

  Complaint copyWith({
    int? id,
    String? customerName,
    String? message,
    String? reply,
    DateTime? createdAt,
    bool? isResolved,
  }) {
    return Complaint(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      message: message ?? this.message,
      reply: reply ?? this.reply,
      createdAt: createdAt ?? this.createdAt,
      isResolved: isResolved ?? this.isResolved,
    );
  }
}


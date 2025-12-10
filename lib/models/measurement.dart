class Measurement {
  final int? id;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  
  // Body measurements
  final double? chest;
  final double? waist;
  final double? hips;
  final double? shoulder;
  final double? sleeveLength;
  final double? shirtLength;
  final double? pantLength;
  final double? inseam;
  final double? neck;
  final double? bicep;
  final double? wrist;
  final double? thigh;
  final double? calf;
  
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Measurement({
    this.id,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    this.chest,
    this.waist,
    this.hips,
    this.shoulder,
    this.sleeveLength,
    this.shirtLength,
    this.pantLength,
    this.inseam,
    this.neck,
    this.bicep,
    this.wrist,
    this.thigh,
    this.calf,
    this.notes,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Measurement copyWith({
    int? id,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    double? chest,
    double? waist,
    double? hips,
    double? shoulder,
    double? sleeveLength,
    double? shirtLength,
    double? pantLength,
    double? inseam,
    double? neck,
    double? bicep,
    double? wrist,
    double? thigh,
    double? calf,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Measurement(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      chest: chest ?? this.chest,
      waist: waist ?? this.waist,
      hips: hips ?? this.hips,
      shoulder: shoulder ?? this.shoulder,
      sleeveLength: sleeveLength ?? this.sleeveLength,
      shirtLength: shirtLength ?? this.shirtLength,
      pantLength: pantLength ?? this.pantLength,
      inseam: inseam ?? this.inseam,
      neck: neck ?? this.neck,
      bicep: bicep ?? this.bicep,
      wrist: wrist ?? this.wrist,
      thigh: thigh ?? this.thigh,
      calf: calf ?? this.calf,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}


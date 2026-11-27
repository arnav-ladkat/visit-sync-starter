class Visit {
  const Visit({
    required this.id,
    required this.patientName,
    required this.address,
    required this.scheduledAt,
    required this.status,
  });

  factory Visit.fromJson(Map<String, Object?> json) => Visit(
    id: json['id'] as String,
    patientName: json['patientName'] as String,
    address: json['address'] as String,
    scheduledAt: DateTime.parse(json['scheduledAt'] as String),
    status: json['status'] as String,
  );

  final String id;
  final String patientName;
  final String address;
  final DateTime scheduledAt;

  /// `scheduled`, `completed` or `cancelled`.
  final String status;
}

class Vitals {
  const Vitals({
    required this.systolic,
    required this.diastolic,
    required this.heartRate,
    required this.temperatureC,
  });

  final int systolic;
  final int diastolic;
  final int heartRate;
  final double temperatureC;

  Map<String, Object?> toJson() => {
    'systolic': systolic,
    'diastolic': diastolic,
    'heartRate': heartRate,
    'temperatureC': temperatureC,
  };
}

// Models are plain Dart classes that map to our backend JSON responses.
// fromJson() parses JSON → Dart object. toJson() serializes for API calls.

class AuthResponse {
  final String token;
  final int userId;
  final String name;
  final String role;
  final bool isNewUser;

  AuthResponse({
    required this.token,
    required this.userId,
    required this.name,
    required this.role,
    required this.isNewUser,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    token: json['token'],
    userId: json['userId'],
    name: json['name'],
    role: json['role'],
    isNewUser: json['isNewUser'] ?? false,
  );
}

class Worker {
  final int id;
  final String name;
  final String skill;
  final String pincode;
  final String city;
  final double dailyRate;
  final String availabilityStatus;
  final double avgRating;
  final int totalJobs;
  final String? profilePhotoUrl;
  final String? bio;
  final bool isVerified;

  Worker({
    required this.id,
    required this.name,
    required this.skill,
    required this.pincode,
    required this.city,
    required this.dailyRate,
    required this.availabilityStatus,
    required this.avgRating,
    required this.totalJobs,
    this.profilePhotoUrl,
    this.bio,
    required this.isVerified,
  });

  factory Worker.fromJson(Map<String, dynamic> json) => Worker(
    id: json['id'],
    name: json['name'],
    skill: json['skill'],
    pincode: json['pincode'] ?? '',
    city: json['city'] ?? '',
    dailyRate: (json['dailyRate'] ?? 0).toDouble(),
    availabilityStatus: json['availabilityStatus'] ?? 'OFFLINE',
    avgRating: (json['avgRating'] ?? 0).toDouble(),
    totalJobs: json['totalJobs'] ?? 0,
    profilePhotoUrl: json['profilePhotoUrl'],
    bio: json['bio'],
    isVerified: json['isVerified'] ?? false,
  );

  // Skill display name (e.g., "ELECTRICIAN" → "Electrician")
  String get skillDisplay => skill.split('_').map((w) =>
    w[0].toUpperCase() + w.substring(1).toLowerCase()).join(' ');

  // Formatted daily rate: "₹850/day"
  String get rateDisplay => '₹${dailyRate.toStringAsFixed(0)}/day';
}

class Job {
  final int id;
  final int employerId;
  final String employerName;
  final int? workerId;
  final String? workerName;
  final String skillRequired;
  final String siteAddress;
  final String pincode;
  final String? description;
  final String status;
  final int? estimatedHours;
  final double? totalAmount;
  final double? platformFee;
  final String paymentStatus;
  final int? workerRating;
  final String? workerFeedback;
  final DateTime? createdAt;

  Job({
    required this.id,
    required this.employerId,
    required this.employerName,
    this.workerId,
    this.workerName,
    required this.skillRequired,
    required this.siteAddress,
    required this.pincode,
    this.description,
    required this.status,
    this.estimatedHours,
    this.totalAmount,
    this.platformFee,
    required this.paymentStatus,
    this.workerRating,
    this.workerFeedback,
    this.createdAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) => Job(
    id: json['id'],
    employerId: json['employerId'],
    employerName: json['employerName'] ?? '',
    workerId: json['workerId'],
    workerName: json['workerName'],
    skillRequired: json['skillRequired'],
    siteAddress: json['siteAddress'],
    pincode: json['pincode'],
    description: json['description'],
    status: json['status'],
    estimatedHours: json['estimatedHours'],
    totalAmount: (json['totalAmount'] ?? 0).toDouble(),
    platformFee: (json['platformFee'] ?? 0).toDouble(),
    paymentStatus: json['paymentStatus'] ?? 'PENDING',
    workerRating: json['workerRating'],
    workerFeedback: json['workerFeedback'],
    createdAt: json['createdAt'] != null
      ? DateTime.parse(json['createdAt']) : null,
  );

  // Total amount including platform fee
  double get workerEarnings => (totalAmount ?? 0) - (platformFee ?? 0);

  // Status badge color
  bool get isPending => status == 'PENDING';
  bool get isActive => status == 'ACCEPTED' || status == 'IN_PROGRESS';
  bool get isCompleted => status == 'COMPLETED';
}

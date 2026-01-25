class UserAttribute {
  final String? gender;
  final int? age;
  final double? stature;
  final double? weight;
  final String? profession;
  final String? testType;
  final String? faceType;
  final String userId;

  UserAttribute({
    this.gender,
    this.age,
    this.stature,
    this.weight,
    this.profession,
    this.testType,
    this.faceType,
    required this.userId,
  });

  factory UserAttribute.fromJson(Map<String, dynamic> json) {
    return UserAttribute(
      gender: json['gender'],
      age: json['age'],
      stature: json['stature']?.toDouble(),
      weight: json['weight']?.toDouble(),
      profession: json['profession'],
      testType: json['testType'],
      faceType: json['faceType'],
      userId: json['userId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (gender != null) 'gender': gender,
      if (age != null) 'age': age,
      if (stature != null) 'stature': stature,
      if (weight != null) 'weight': weight,
      if (profession != null) 'profession': profession,
      if (testType != null) 'testType': testType,
      if (faceType != null) 'faceType': faceType,
      'userId': userId,
    };
  }

  // Verificar si todos los campos están completos
  bool get isComplete {
    return gender != null &&
        age != null &&
        stature != null &&
        weight != null &&
        profession != null &&
        testType != null &&
        faceType != null;
  }
}

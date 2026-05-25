class JobModel {
  final String id;
  final String title;
  final String company;
  final String experience;
  final String skills;

  JobModel({
    required this.id,
    required this.title,
    required this.company,
    required this.experience,
    required this.skills,
  });

  JobModel copyWith({
    String? id,
    String? title,
    String? company,
    String? experience,
    String? skills,
  }) {
    return JobModel(
      id: id ?? this.id,
      title: title ?? this.title,
      company: company ?? this.company,
      experience: experience ?? this.experience,
      skills: skills ?? this.skills,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'company': company,
      'experience': experience,
      'skills': skills,
    };
  }

  factory JobModel.fromMap(Map<String, dynamic> map) {
    return JobModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      company: map['company']?.toString() ?? '',
      experience: map['experience']?.toString() ?? '',
      skills: map['skills']?.toString() ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is JobModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

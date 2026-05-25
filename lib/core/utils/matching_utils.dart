int calculateMatch(String resumeSkills, String jdSkills) {
  final resume = resumeSkills
      .toLowerCase()
      .split(',')
      .map((skill) => skill.trim())
      .where((skill) => skill.isNotEmpty)
      .toSet();
  final jobDescription = jdSkills
      .toLowerCase()
      .split(',')
      .map((skill) => skill.trim())
      .where((skill) => skill.isNotEmpty)
      .toList();

  if (jobDescription.isEmpty) {
    return 0;
  }

  final matched = jobDescription.where(resume.contains).length;
  return ((matched / jobDescription.length) * 100).round();
}

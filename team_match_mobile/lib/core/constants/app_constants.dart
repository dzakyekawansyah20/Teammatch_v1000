class AppConstants {
  AppConstants._();

  /// Daftar resmi program studi sistem TeamMatch (4 Prodi Resmi)
  static const List<String> studyPrograms = [
    'TRPL',
    'TRI',
    'TRE',
    'MI',
  ];

  /// Daftar 9 pilihan keahlian (skills) terstruktur resmi TeamMatch
  static const List<String> allowedSkills = [
    'Backend',
    'Frontend',
    'UI/UX',
    'Mobile Dev',
    'Flutter',
    'IoT',
    'Machine Learning',
    'Data Science',
    'DevOps',
  ];

  /// Pilihan status ketersediaan kolaborasi
  static const List<String> availabilityOptions = [
    'Tersedia',
    'Terbatas',
    'Sibuk',
  ];
}

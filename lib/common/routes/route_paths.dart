abstract final class RoutePaths {
  static const splash = '/';
  static const login = '/login';
  static const home = '/home';
  static const profile = '/profile';
  static const placeholder = '/placeholder/:tile';
  static const placeholderTileParameter = 'tile';
  static const notificationsTile = 'notifications';
  static const notifications = '/placeholder/notifications';
  static const curriculum = '/curriculum';
  static const curriculumProgram = '/curriculum/program';
  static const syllabus = '/curriculum/program/syllabus/:courseCode';
  static const syllabusCourseParameter = 'courseCode';
  static const syllabusTrackQueryParameter = 'trackCode';
  static const plos = '/curriculum/plos';

  static String placeholderFor(String tile) =>
      '/placeholder/${Uri.encodeComponent(tile)}';

  static String syllabusFor(String courseCode, {String? trackCode}) {
    final base =
        '/curriculum/program/syllabus/${Uri.encodeComponent(courseCode)}';
    if (trackCode == null || trackCode.trim().isEmpty) {
      return base;
    }
    return '$base?$syllabusTrackQueryParameter=${Uri.encodeQueryComponent(trackCode)}';
  }
}

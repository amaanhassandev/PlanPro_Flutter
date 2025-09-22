/// Keep endpoints here only (no base URL).
/// Group by feature/module so it scales.
class ApiRoutes {
  // Tips
  static const String tips = '/tips';
  static const String randomTip = '/tips/random';
  static const String categories = '/categories';

  // Quiz
  static const String quizCategories = '/quiz/categories';
  static const String quizQuestions = '/quiz/questions';
  static const String quizScore = '/quiz/score';

  // Roadmaps (NEW)
  static const String roadmapCategories = '/roadmaps/categories';
  static const String roadmapCareers = '/roadmaps/careers';
  static const String roadmapCareer = '/roadmaps/careers';

  // Courses (NEW)
  static const String courses = '/courses';
  static const String courseSkills = '/courses/skills';
  static const String coursePlatforms = '/courses/platforms';

  // Jobs
  static const String jobs = '/jobs';
  static const String jobRoles = '/jobs/roles';

  // Interview Tips
  static const String interviewTopics = '/interview/topics';
  static const String interviewResources = '/interview/resources';
  static const String interviewTips = '/interview/tips';

  // --- Mock Interview ---
  static const miTopics = '/interview/topics';
  static const miQuestions = '/interview/questions';
  static const miSubmit = '/interview/submit';

  // Cover Letter
  static const String clGenerate = '/cover-letter/generate';
  static String clPdf(String id) => '/cover-letter/pdf/$id';

  // Add more modules...
}

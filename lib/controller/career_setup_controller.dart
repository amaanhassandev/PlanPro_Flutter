import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../firebase_repo/auth_repo.dart';
import '../firebase_repo/careerprofile_repo.dart';
import '../helper_functions/snackbar_helper.dart';
import '../screens/home_screen/home_screen.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// Models
/// ─────────────────────────────────────────────────────────────────────────

class CareerStep {
  final String id;
  final String title;
  final String subtitle;
  final RxBool completed;

  CareerStep({
    required this.id,
    required this.title,
    required this.subtitle,
    bool isDone = false,
  }) : completed = isDone.obs;
}

class EducationEntry {
  final RxnString degree = RxnString(); // e.g., Bachelor
  final RxnString fieldOfStudy = RxnString(); // e.g., Computer Science
  final TextEditingController institute = TextEditingController();
  final TextEditingController city = TextEditingController();
  final RxnString country = RxnString();
  final TextEditingController graduationYear = TextEditingController();

  void dispose() {
    institute.dispose();
    city.dispose();
    graduationYear.dispose();
  }
}

class ExperienceEntry {
  final TextEditingController designation = TextEditingController();
  final TextEditingController employer = TextEditingController();
  final TextEditingController city = TextEditingController();
  final RxnString country = RxnString();
  final TextEditingController fromDate = TextEditingController(); // ISO/string
  final TextEditingController toDate = TextEditingController(); // ISO/string
  final RxBool isCurrent = false.obs;
  final TextEditingController responsibilities =
      TextEditingController(); // free text / bullets

  void dispose() {
    designation.dispose();
    employer.dispose();
    city.dispose();
    fromDate.dispose();
    toDate.dispose();
    responsibilities.dispose();
  }
}

class OrganizationEntry {
  final TextEditingController name =
      TextEditingController(); // Organization/Club
  final TextEditingController role = TextEditingController();
  final TextEditingController city = TextEditingController();
  final RxnString country = RxnString();
  final TextEditingController fromDate = TextEditingController();
  final TextEditingController toDate = TextEditingController();
  final RxBool isCurrent = false.obs;
  final TextEditingController description = TextEditingController();

  void dispose() {
    name.dispose();
    role.dispose();
    city.dispose();
    fromDate.dispose();
    toDate.dispose();
    description.dispose();
  }
}

class LanguageEntry {
  final RxnString language = RxnString();
  final RxnString proficiency =
      RxnString(); // Basic / Conversational / Fluent / Native
}

/// ─────────────────────────────────────────────────────────────────────────
/// Controller
/// ─────────────────────────────────────────────────────────────────────────

class CareerSetupController extends GetxController {
  /// Steps (removed Preferences; Experience & Organizations are optional)
  final steps = <CareerStep>[
    CareerStep(id: 'personal', title: 'Personal', subtitle: 'Basic details'),
    CareerStep(
        id: 'education', title: 'Education', subtitle: 'Degrees & majors'),
    CareerStep(
        id: 'experience',
        title: 'Experience',
        subtitle: 'Work history (optional)'),
    CareerStep(
        id: 'orgs',
        title: 'Organizations',
        subtitle: 'Volunteering (optional)'),
    CareerStep(
        id: 'interests', title: 'Interests', subtitle: 'Fields you like'),
    CareerStep(id: 'skills', title: 'Skills', subtitle: 'Tech & soft skills'),
    CareerStep(id: 'languages', title: 'Languages', subtitle: 'What you speak'),
    CareerStep(id: 'review', title: 'Review', subtitle: 'Confirm & finish'),
  ].obs;

  final currentStep = 0.obs;
  int get totalSteps => steps.length;

  // New Varibles
  final enteredFromDrawer = false.obs;
  final hadExistingProfile = false.obs;

  double get progress {
    final done = steps.where((s) => s.completed.value).length;
    return done / totalSteps;
  }

  /// ── Dictionaries / Options (easy to extend later)

  final genders = const ['Male', 'Female', 'Non-binary', 'Prefer not to say'];

  /// Popular countries (can extend)
  final countries = const [
    'Pakistan',
    'India',
    'United States',
    'United Kingdom',
    'Canada',
    'Australia',
    'Germany',
    'France',
    'Italy',
    'Spain',
    'Netherlands',
    'Sweden',
    'Norway',
    'United Arab Emirates',
    'Saudi Arabia',
    'Qatar',
    'Turkey',
    'China',
    'Japan',
    'South Korea',
    'Singapore',
    'Malaysia'
  ];

  /// Degrees → allowed majors (for fieldOfStudy dropdown)
  final degrees = const ['High School', 'Diploma', 'Bachelor', 'Master', 'PhD'];
  final Map<String, List<String>> degreeToMajors = const {
    'High School': ['Science', 'Arts', 'Commerce'],
    'Diploma': [
      'Information Technology',
      'Computer Science',
      'Business',
      'Design',
      'Accounting'
    ],
    'Bachelor': [
      'Computer Science',
      'Software Engineering',
      'Information Technology',
      'Electrical Engineering',
      'Mechanical Engineering',
      'Civil Engineering',
      'Business Administration (BBA)',
      'Accounting & Finance',
      'Economics',
      'Psychology',
      'Design (Graphic/UI/UX)'
    ],
    'Master': [
      'Computer Science',
      'Data Science',
      'Software Engineering',
      'MBA',
      'Electrical Engineering',
      'Mechanical Engineering',
      'Civil Engineering',
      'Design',
      'Economics',
      'Public Policy'
    ],
    'PhD': [
      'Computer Science',
      'Data Science',
      'Engineering',
      'Economics',
      'Business',
      'Design',
      'Mathematics',
      'Physics'
    ],
  };

  List<String> majorsFor(String? degree) =>
      degreeToMajors[degree] ?? const <String>[];

  /// Interests & skills (expand freely)
  final interestOptions = const [
    'Software Engineering',
    'Data Science',
    'Product Management',
    'UI/UX Design',
    'Marketing',
    'Finance',
    'Operations',
    'HR',
    'Sales'
  ];

  final technicalSkills = const [
    'Dart/Flutter',
    'React',
    'Node.js',
    'Python',
    'Java',
    'Kotlin',
    'Swift',
    'SQL',
    'NoSQL',
    'AWS',
    'GCP',
    'Docker',
    'Kubernetes',
    'Figma',
    'Git'
  ];

  final softSkills = const [
    'Communication',
    'Teamwork',
    'Problem Solving',
    'Leadership',
    'Time Management',
    'Adaptability',
    'Creativity',
    'Critical Thinking'
  ];

  final languageOptions = const [
    'English',
    'Urdu',
    'Hindi',
    'Arabic',
    'Chinese (Mandarin)',
    'French',
    'German',
    'Spanish',
    'Japanese',
    'Korean'
  ];
  final proficiencyOptions = const [
    'Basic',
    'Conversational',
    'Fluent',
    'Native'
  ];

  /// ── Personal
  final fullNameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final RxnString gender = RxnString();
  final linkedinCtrl = TextEditingController(); // optional
  final addressCtrl = TextEditingController(); // optional
  final cityCtrl = TextEditingController();
  final RxnString country = RxnString();

  /// ── Education (multi)
  final educations = <EducationEntry>[].obs;

  /// ── Experience (multi, optional)
  final experiences = <ExperienceEntry>[].obs;

  /// ── Organizations/Volunteering (multi, optional)
  final orgs = <OrganizationEntry>[].obs;

  /// ── Interests, Skills, Languages
  final selectedInterests = <String>{}.obs;
  final selectedTechnicalSkills = <String>{}.obs;
  final selectedSoftSkills = <String>{}.obs;

  final languages = <LanguageEntry>[].obs;

  /// ─────────────────────────────────────────────────────────────────────────
  /// Add / Remove helpers
  /// ─────────────────────────────────────────────────────────────────────────

  void addEducation({String? degree}) {
    final e = EducationEntry();
    e.degree.value = degree;
    educations.add(e);
  }

  void removeEducation(int index) {
    if (index >= 0 && index < educations.length) {
      educations[index].dispose();
      educations.removeAt(index);
    }
  }

  void addExperience() {
    experiences.add(ExperienceEntry());
  }

  void removeExperience(int index) {
    if (index >= 0 && index < experiences.length) {
      experiences[index].dispose();
      experiences.removeAt(index);
    }
  }

  void toggleExperienceCurrent(int index, bool value) {
    if (index >= 0 && index < experiences.length) {
      experiences[index].isCurrent.value = value;
      if (value) {
        experiences[index].toDate.text = '';
      }
    }
  }

  void addOrganization() {
    orgs.add(OrganizationEntry());
  }

  void removeOrganization(int index) {
    if (index >= 0 && index < orgs.length) {
      orgs[index].dispose();
      orgs.removeAt(index);
    }
  }

  void toggleOrganizationCurrent(int index, bool value) {
    if (index >= 0 && index < orgs.length) {
      orgs[index].isCurrent.value = value;
      if (value) {
        orgs[index].toDate.text = '';
      }
    }
  }

  void addLanguage() {
    final l = LanguageEntry();
    languages.add(l);
  }

  void removeLanguage(int index) {
    if (index >= 0 && index < languages.length) {
      languages.removeAt(index);
    }
  }

  void toggleInterest(String v) {
    if (selectedInterests.contains(v)) {
      selectedInterests.remove(v);
    } else {
      selectedInterests.add(v);
    }
  }

  void toggleTechnicalSkill(String v) {
    if (selectedTechnicalSkills.contains(v)) {
      selectedTechnicalSkills.remove(v);
    } else {
      selectedTechnicalSkills.add(v);
    }
  }

  void toggleSoftSkill(String v) {
    if (selectedSoftSkills.contains(v)) {
      selectedSoftSkills.remove(v);
    } else {
      selectedSoftSkills.add(v);
    }
  }

  /// ─────────────────────────────────────────────────────────────────────────
  /// Validation
  /// ─────────────────────────────────────────────────────────────────────────

  bool _isEmailValid(String email) {
    final re = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return re.hasMatch(email);
  }

  bool validateStep(int idx) {
    switch (steps[idx].id) {
      case 'personal':
        if (fullNameCtrl.text.trim().isEmpty ||
            emailCtrl.text.trim().isEmpty ||
            phoneCtrl.text.trim().isEmpty ||
            gender.value == null ||
            cityCtrl.text.trim().isEmpty ||
            country.value == null) {
          SnackbarHelper.warning(
            'Missing info',
            'Please fill name, email, mobile, gender, city and country.',
          );
          return false;
        }
        if (!_isEmailValid(emailCtrl.text.trim())) {
          SnackbarHelper.warning(
              'Invalid email', 'Please enter a valid email.');
          return false;
        }
        // LinkedIn optional; address optional
        return true;

      case 'education':
        if (educations.isEmpty) {
          SnackbarHelper.info(
              'Add education', 'Please add at least one education.');
          return false;
        }
        for (final e in educations) {
          final degree = e.degree.value;
          final year = int.tryParse(e.graduationYear.text.trim());
          if (degree == null ||
              e.institute.text.trim().isEmpty ||
              e.city.text.trim().isEmpty ||
              e.country.value == null ||
              year == null ||
              year < 1950 ||
              year > DateTime.now().year + 1) {
            SnackbarHelper.warning('Check education',
                'Fill degree, institute, city, country and a valid graduation year.');
            return false;
          }
          // fieldOfStudy required for Diploma/Bachelor/Master/PhD; optional for High School
          if (degree != 'High School' && (e.fieldOfStudy.value == null)) {
            SnackbarHelper.warning('Select major',
                'Pick a field of study for $degree (e.g., Computer Science).');
            return false;
          }
        }
        return true;

      case 'experience':
        // Optional — if empty, allow pass
        if (experiences.isEmpty) return true;
        for (final x in experiences) {
          if (x.designation.text.trim().isEmpty ||
              x.employer.text.trim().isEmpty ||
              x.city.text.trim().isEmpty ||
              x.country.value == null ||
              x.fromDate.text.trim().isEmpty ||
              (!x.isCurrent.value && x.toDate.text.trim().isEmpty)) {
            SnackbarHelper.warning('Check experience',
                'Fill designation, employer, city, country, from date and to date (or mark as current).');
            return false;
          }
        }
        return true;

      case 'orgs':
        // Optional — if empty, allow pass
        if (orgs.isEmpty) return true;
        for (final o in orgs) {
          if (o.name.text.trim().isEmpty ||
              o.role.text.trim().isEmpty ||
              o.city.text.trim().isEmpty ||
              o.country.value == null ||
              o.fromDate.text.trim().isEmpty ||
              (!o.isCurrent.value && o.toDate.text.trim().isEmpty)) {
            SnackbarHelper.warning('Check organization',
                'Fill org name, role, city, country, from date and to date (or mark as current).');
            return false;
          }
        }
        return true;

      case 'interests':
        if (selectedInterests.isEmpty) {
          SnackbarHelper.info(
              'Pick interests', 'Select at least one interest.');
          return false;
        }
        return true;

      case 'skills':
        if (selectedTechnicalSkills.isEmpty && selectedSoftSkills.isEmpty) {
          SnackbarHelper.info(
              'Add skills', 'Choose at least one skill (tech or soft).');
          return false;
        }
        return true;

      case 'languages':
        if (languages.isEmpty) {
          SnackbarHelper.info(
              'Add a language', 'Select at least one language.');
          return false;
        }
        for (final l in languages) {
          if (l.language.value == null || l.proficiency.value == null) {
            SnackbarHelper.warning(
                'Language details', 'Choose both language and proficiency.');
            return false;
          }
        }
        return true;

      case 'review':
      default:
        return true;
    }
  }

  /// Mark step complete (used by next/skip)
  void markCompleted(int idx) {
    steps[idx].completed.value = true;
  }

  /// ─────────────────────────────────────────────────────────────────────────
  /// Navigation
  /// ─────────────────────────────────────────────────────────────────────────

  void next() {
    final idx = currentStep.value;
    if (!validateStep(idx)) return;
    markCompleted(idx);

    if (idx < totalSteps - 1) {
      currentStep.value = idx + 1;
    } else {
      finish();
    }
  }

  void back() {
    final idx = currentStep.value;
    if (idx > 0) currentStep.value = idx - 1;
  }

  /// For optional steps (Experience, Orgs) — mark complete and move on
  void skipCurrentStep() {
    final idx = currentStep.value;
    // Only allow skip on optional steps
    final id = steps[idx].id;
    if (id == 'experience' || id == 'orgs') {
      markCompleted(idx);
      if (idx < totalSteps - 1) {
        currentStep.value = idx + 1;
      } else {
        finish();
      }
    }
  }

  /// Prefill from users/{uid} (auth repo) first, then overlay career/personal if present
  Future<void> prefillPersonal() async {
    final authRepo = Get.find<FirebaseAuthRepository>();
    final uid = authRepo.currentUser?.uid;
    if (uid == null) return;

    try {
      // 1) Seed from users/{uid}
      final profile = await authRepo.getUserProfile(uid);
      if (profile != null) {
        fullNameCtrl.text = profile.name;
        emailCtrl.text = profile.email;
        if ((profile.phone ?? '').isNotEmpty) {
          phoneCtrl.text = profile.phone!;
        }
      }
    } catch (_) {
      // swallow; user can still type manually
    }
  }

  Map<String, dynamic> buildCareerPayload() {
    return {
      'personal': {
        'fullName': fullNameCtrl.text.trim(),
        'email': emailCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
        'gender': gender.value,
        'linkedin': linkedinCtrl.text.trim(),
        'address': addressCtrl.text.trim(),
        'city': cityCtrl.text.trim(),
        'country': country.value,
      },
      'education': educations.map((e) {
        return {
          'degree': e.degree.value,
          'fieldOfStudy': e.fieldOfStudy.value,
          'institute': e.institute.text.trim(),
          'city': e.city.text.trim(),
          'country': e.country.value,
          'graduationYear': int.tryParse(e.graduationYear.text.trim()),
        };
      }).toList(),
      'experience': experiences.map((x) {
        return {
          'designation': x.designation.text.trim(),
          'employer': x.employer.text.trim(),
          'city': x.city.text.trim(),
          'country': x.country.value,
          'fromDate':
              x.fromDate.text.trim(), // keep as string; use ISO if you can
          'toDate': x.isCurrent.value ? null : x.toDate.text.trim(),
          'isCurrent': x.isCurrent.value,
          'responsibilities': x.responsibilities.text.trim(),
        };
      }).toList(),
      'organizations': orgs.map((o) {
        return {
          'name': o.name.text.trim(),
          'role': o.role.text.trim(),
          'city': o.city.text.trim(),
          'country': o.country.value,
          'fromDate': o.fromDate.text.trim(),
          'toDate': o.isCurrent.value ? null : o.toDate.text.trim(),
          'isCurrent': o.isCurrent.value,
          'description': o.description.text.trim(),
        };
      }).toList(),
      'interests': selectedInterests.toList(),
      'skills': {
        'technical': selectedTechnicalSkills.toList(),
        'soft': selectedSoftSkills.toList(),
      },
      'languages': languages.map((l) {
        return {
          'language': l.language.value,
          'proficiency': l.proficiency.value,
        };
      }).toList(),
      'completedSteps': steps.map((s) {
        return {
          'id': s.id,
          'completed': s.completed.value,
        };
      }).toList(),
    };
  }

  Future<void> loadExistingProfile() async {
    final authRepo = Get.find<FirebaseAuthRepository>();
    final careerRepo = Get.find<CareerProfileRepository>();
    final uid = authRepo.currentUser?.uid;
    if (uid == null) return;

    try {
      final data = await careerRepo.fetch(uid);
      if (data == null) return;

      hadExistingProfile.value = true;

      // ── personal
      final p = (data['personal'] as Map?)?.cast<String, dynamic>();
      if (p != null) {
        fullNameCtrl.text = (p['fullName'] ?? '') as String;
        emailCtrl.text = (p['email'] ?? '') as String;
        phoneCtrl.text = (p['phone'] ?? '') as String;
        gender.value = p['gender'] as String?;
        linkedinCtrl.text = (p['linkedin'] ?? '') as String;
        addressCtrl.text = (p['address'] ?? '') as String;
        cityCtrl.text = (p['city'] ?? '') as String;
        country.value = p['country'] as String?;
      }

      // ── education
      for (final e in educations) {
        e.dispose();
      }
      educations.clear();
      final eduList = data['education'] as List?;
      if (eduList != null) {
        for (final e in eduList) {
          final m = Map<String, dynamic>.from(e as Map);
          final entry = EducationEntry()
            ..degree.value = m['degree'] as String?
            ..fieldOfStudy.value = m['fieldOfStudy'] as String?;
          entry.institute.text = (m['institute'] ?? '') as String;
          entry.city.text = (m['city'] ?? '') as String;
          entry.country.value = m['country'] as String?;
          final gy = m['graduationYear'];
          entry.graduationYear.text = gy?.toString() ?? '';
          educations.add(entry);
        }
      }

      // ── experience
      for (final x in experiences) {
        x.dispose();
      }
      experiences.clear();
      final expList = data['experience'] as List?;
      if (expList != null) {
        for (final e in expList) {
          final m = Map<String, dynamic>.from(e as Map);
          final x = ExperienceEntry();
          x.designation.text = (m['designation'] ?? '') as String;
          x.employer.text = (m['employer'] ?? '') as String;
          x.city.text = (m['city'] ?? '') as String;
          x.country.value = m['country'] as String?;
          x.fromDate.text = (m['fromDate'] ?? '') as String;
          x.toDate.text = (m['toDate'] ?? '') as String;
          x.isCurrent.value = m['isCurrent'] == true;
          x.responsibilities.text = (m['responsibilities'] ?? '') as String;
          experiences.add(x);
        }
      }

      // ── organizations
      for (final o in orgs) {
        o.dispose();
      }
      orgs.clear();
      final orgList = data['organizations'] as List?;
      if (orgList != null) {
        for (final e in orgList) {
          final m = Map<String, dynamic>.from(e as Map);
          final o = OrganizationEntry();
          o.name.text = (m['name'] ?? '') as String;
          o.role.text = (m['role'] ?? '') as String;
          o.city.text = (m['city'] ?? '') as String;
          o.country.value = m['country'] as String?;
          o.fromDate.text = (m['fromDate'] ?? '') as String;
          o.toDate.text = (m['toDate'] ?? '') as String;
          o.isCurrent.value = m['isCurrent'] == true;
          o.description.text = (m['description'] ?? '') as String;
          orgs.add(o);
        }
      }

      // ── interests & skills
      selectedInterests
        ..clear()
        ..addAll(List<String>.from((data['interests'] as List?) ?? const []));
      final skills = (data['skills'] as Map?)?.cast<String, dynamic>();
      selectedTechnicalSkills
        ..clear()
        ..addAll(
            List<String>.from((skills?['technical'] as List?) ?? const []));
      selectedSoftSkills
        ..clear()
        ..addAll(List<String>.from((skills?['soft'] as List?) ?? const []));

      // ── languages
      languages.clear();
      final langs = data['languages'] as List?;
      if (langs != null) {
        for (final l in langs) {
          final m = Map<String, dynamic>.from(l as Map);
          final le = LanguageEntry();
          le.language.value = m['language'] as String?;
          le.proficiency.value = m['proficiency'] as String?;
          languages.add(le);
        }
      }

      // ── completed steps (if stored)
      final cs = data['completedSteps'] as List?;
      if (cs != null) {
        final map = {
          for (final s in cs)
            ((s as Map)['id'] as String?): ((s)['completed'] == true)
        };
        for (final step in steps) {
          final v = map[step.id];
          if (v != null) step.completed.value = v;
        }
      }
    } catch (_) {
      // ignore; user can fill manually
    } finally {
      // ensure one empty row if none present
      if (educations.isEmpty) addEducation(degree: 'Bachelor');
      if (languages.isEmpty) addLanguage();
    }
  }

  void finish() async {
    final authRepo = Get.find<FirebaseAuthRepository>();
    final careerRepo = Get.find<CareerProfileRepository>();
    final uid = authRepo.currentUser?.uid;

    if (uid == null) {
      SnackbarHelper.warning('Not signed in', 'Please sign in first.');
      return;
    }

    try {
      final data = buildCareerPayload();

      // 1) upsert career profile
      await careerRepo.upsert(uid: uid, data: data);

      // 2) mark onboarding complete (safe to call again)
      await authRepo.completeOnboarding(uid);

      SnackbarHelper.success('Setup complete', 'Your career profile is saved.');

      // Navigation rule:
      // - If user had an existing profile and came from drawer -> go back
      // - Otherwise (first time) -> go to Home
      // if (hadExistingProfile.value && enteredFromDrawer.value) {
      // } else {
      Get.offAll(() => HomeScreen());
      //}
    } catch (e) {
      SnackbarHelper.error('Save failed', e.toString());
    }
  }

  /// ─────────────────────────────────────────────────────────────────────────
  /// Lifecycle
  /// ─────────────────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();

    // How user entered this flow
    enteredFromDrawer.value =
        (Get.arguments is Map) && (Get.arguments['entry'] == 'drawer');

    // Seed from auth profile
    prefillPersonal();

    // Load previously saved career profile (if any)
    loadExistingProfile();
  }

  @override
  void onClose() {
    // Personal
    fullNameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    linkedinCtrl.dispose();
    addressCtrl.dispose();
    cityCtrl.dispose();

    // Education
    for (final e in educations) {
      e.dispose();
    }

    // Experience
    for (final x in experiences) {
      x.dispose();
    }

    // Orgs
    for (final o in orgs) {
      o.dispose();
    }

    // Languages: no controllers to dispose
    super.onClose();
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CareerQuizScreen extends StatefulWidget {
  const CareerQuizScreen({super.key});

  @override
  State<CareerQuizScreen> createState() => _CareerQuizScreenState();
}

class _CareerQuizScreenState extends State<CareerQuizScreen> {
  int currentIndex = 0;
  Map<String, int> personalityScores = {
    'Creative': 0,
    'Analytical': 0,
    'Social': 0,
    'Organized': 0,
  };

  final List<Map<String, dynamic>> quizQuestions = [
    {
      'question': 'What type of task do you enjoy the most?',
      'options': {
        'Designing or creating something new': 'Creative',
        'Solving puzzles or analyzing data': 'Analytical',
        'Helping or working with people': 'Social',
        'Planning and organizing events': 'Organized',
      }
    },
    {
      'question': 'How do you prefer to work?',
      'options': {
        'In a flexible, open-ended environment': 'Creative',
        'With clear logic and structure': 'Analytical',
        'Collaboratively in a team': 'Social',
        'With to-do lists and schedules': 'Organized',
      }
    },
    {
      'question': 'Which career sounds more exciting?',
      'options': {
        'Graphic Designer': 'Creative',
        'Data Analyst': 'Analytical',
        'Psychologist': 'Social',
        'Project Manager': 'Organized',
      }
    },
  ];

  void _selectAnswer(String personalityType) {
    setState(() {
      personalityScores[personalityType] =
          personalityScores[personalityType]! + 1;
      if (currentIndex < quizQuestions.length - 1) {
        currentIndex++;
      } else {
        _showResultDialog();
      }
    });
  }

  void _showResultDialog() {
    final topType = personalityScores.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;

    String careerSuggestion = '';
    switch (topType) {
      case 'Creative':
        careerSuggestion = 'UI/UX Designer, Animator, Content Creator';
        break;
      case 'Analytical':
        careerSuggestion = 'Data Scientist, Software Engineer, Economist';
        break;
      case 'Social':
        careerSuggestion = 'HR, Counselor, Public Relations Specialist';
        break;
      case 'Organized':
        careerSuggestion = 'Project Manager, Business Analyst, Auditor';
        break;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Career Match Result"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("🧠 You are mostly: $topType"),
            const SizedBox(height: 10),
            Text("✨ Suggested Careers:\n$careerSuggestion"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.back(); // Return to previous screen
            },
            child: const Text("Done"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = quizQuestions[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Career Quiz"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              "Question ${currentIndex + 1} of ${quizQuestions.length}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),
            Text(
              currentQuestion['question'],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            ...(currentQuestion['options'] as Map<String, String>)
                .entries
                .map((entry) {
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                child: ElevatedButton(
                  onPressed: () => _selectAnswer(entry.value),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(entry.key, style: const TextStyle(fontSize: 16)),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

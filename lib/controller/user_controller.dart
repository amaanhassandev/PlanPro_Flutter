import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/question_model.dart';

class QuizController extends GetxController {
  final RxInt currentIndex = 0.obs;
  final RxInt score = 0.obs;
  final RxInt selectedOption = (-1).obs;

  final List<Question> questions = [
    Question(
      question: "What is the most important part of a resume?",
      options: ["Photo", "Work Experience", "Favorite Color", "Birthday"],
      correctIndex: 1,
    ),
    Question(
      question: "What should you research before an interview?",
      options: ["Weather", "Company & Role", "Lunch Options", "Nothing"],
      correctIndex: 1,
    ),
  ];

  void nextQuestion() {
    if (selectedOption.value == questions[currentIndex.value].correctIndex) {
      score.value++;
    }

    if (currentIndex.value < questions.length - 1) {
      currentIndex.value++;
      selectedOption.value = -1;
    } else {
      Get.defaultDialog(
        title: "Quiz Completed",
        content: Text("Your score: ${score.value}/${questions.length}"),
        confirm: ElevatedButton(
          onPressed: () {
            Get.back(); // close dialog
            Get.back(); // go back to previous screen
          },
          child: const Text("Finish"),
        ),
      );
    }
  }
}

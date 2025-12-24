import 'package:flutter/material.dart';
import 'dart:async';

class AptitudeTest extends StatefulWidget {
  const AptitudeTest({super.key});

  @override
  State<AptitudeTest> createState() => _AptitudeTestState();
}

class _AptitudeTestState extends State<AptitudeTest>
    with SingleTickerProviderStateMixin {
  final int totalQuestions = 50;

  Map<String, String> answers = {};
  int currentQuestionIndex = 0;
  Set<int> visitedQuestions = {0};
  String message = "";
  bool showResults = false;

  // ---------------- Questions ----------------
  late List<Map<String, dynamic>> questions;

  @override
  void initState() {
    super.initState();
    questions = List.generate(totalQuestions, (i) {
      int idx = i + 1;
      if (idx <= 20) {
        return {
          'id': 'q$idx',
          'text': 'Question $idx: Sample text for question $idx',
          'options': [
            'Option A',
            'Option B',
            'Option C',
          ],
        };
      } else {
        return {
          'id': 'q$idx',
          'text': '$idx. Placeholder question $idx — choose one option.',
          'options': ['Option A', 'Option B', 'Option C'],
        };
      }
    });
  }

  // ---------------- Handlers ----------------
  void handleAnswer(String questionId, String option) {
    setState(() {
      answers[questionId] = option;
    });
  }

  void handleNext() {
    if (currentQuestionIndex < totalQuestions - 1) {
      setState(() {
        currentQuestionIndex++;
        visitedQuestions.add(currentQuestionIndex);
        if (currentQuestionIndex == 25) {
          showMessage("Halfway there! Keep going 🎉");
        }
      });
    }
  }

  void handleSubmit() {
    setState(() {
      showResults = true;
      showMessage("Congratulations! You completed the quiz 🎉", true);
    });
    Timer(const Duration(seconds: 2), () {
      Navigator.pushNamed(context, '/dashboard');
    });
  }

  void showMessage(String text, [bool isFinal = false]) {
    setState(() {
      message = text;
    });
    if (!isFinal) {
      Timer(const Duration(seconds: 3), () {
        setState(() {
          message = "";
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[currentQuestionIndex];
    final isLastQuestion = currentQuestionIndex == questions.length - 1;

    int answeredCount = answers.length;
    int notAnsweredCount = totalQuestions - answeredCount;
    int visitedCount = visitedQuestions.length;
    int notVisitedCount = totalQuestions - visitedQuestions.length;

    double ballX = (currentQuestionIndex / (totalQuestions - 1)) *
        (MediaQuery.of(context).size.width * 0.25);

    bool isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      body: SafeArea(
        child: isMobile
            ? SingleChildScrollView(
                child: Column(
                  children: [
                    buildSidebar(answeredCount, notAnsweredCount,
                        visitedCount, notVisitedCount),
                    buildMainQuiz(currentQuestion, isLastQuestion),
                    buildProgressGame(ballX),
                  ],
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.25,
                    child: buildSidebar(answeredCount, notAnsweredCount,
                        visitedCount, notVisitedCount),
                  ),
                  Expanded(
                    flex: 2,
                    child: buildMainQuiz(currentQuestion, isLastQuestion),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.25,
                    child: buildProgressGame(ballX),
                  ),
                ],
              ),
      ),
    );
  }

  // ---------------- Sidebar ----------------
  Widget buildSidebar(int answeredCount, int notAnsweredCount,
      int visitedCount, int notVisitedCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text("Quiz Progress",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          buildProgress("Answered", answeredCount, Colors.green),
          buildProgress("Unanswered", notAnsweredCount, Colors.red),
          buildProgress("Visited", visitedCount, Colors.blue),
          buildProgress("Not Visited", notVisitedCount, Colors.grey),
          const SizedBox(height: 16),
          const Text("Question Navigation",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SizedBox(
            height: 300, // ✅ fixed height with scroll
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: List.generate(totalQuestions, (index) {
                  Color bg;
                  if (index == currentQuestionIndex) {
                    bg = Colors.blue;
                  } else if (answers[questions[index]['id']] != null) {
                    bg = Colors.green;
                  } else {
                    bg = Colors.grey.shade300;
                  }
                  return Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                          color: bg == Colors.grey.shade300
                              ? Colors.black
                              : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Main Quiz ----------------
  Widget buildMainQuiz(Map<String, dynamic> currentQuestion, bool isLastQuestion) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text("Aptitude Test",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (!showResults)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Answer honestly for accurate guidance",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue),
                textAlign: TextAlign.center,
              ),
            ),
          const SizedBox(height: 16),
          if (!showResults)
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      currentQuestion['text'],
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 12),
                    Column(
                      children: List.generate(
                          currentQuestion['options'].length, (i) {
                        String option = currentQuestion['options'][i];
                        bool selected =
                            answers[currentQuestion['id']] == option;
                        return GestureDetector(
                          onTap: () {
                            handleAnswer(currentQuestion['id'], option);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: selected
                                      ? Colors.blue
                                      : Colors.grey.shade300,
                                  width: 2),
                              color: selected
                                  ? Colors.blue.shade50
                                  : Colors.white,
                            ),
                            child: Row(
                              children: [
                                Radio<String>(
                                  value: option,
                                  groupValue: answers[currentQuestion['id']],
                                  onChanged: (value) {
                                    handleAnswer(
                                        currentQuestion['id'], value!);
                                  },
                                  activeColor: Colors.blue,
                                ),
                                Expanded(child: Text(option)),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () {
                          if (isLastQuestion) {
                            handleSubmit();
                          } else {
                            handleNext();
                          }
                        },
                        child: Text(
                            isLastQuestion ? "Submit Answers" : "Next"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (showResults)
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      "Your Results",
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        resultBox("Suggested Stream", "To be computed"),
                        resultBox("Personality Type", "Innovator"),
                        resultBox(
                            "Next Step",
                            "Explore courses in your suggested stream",
                            buttonText: "Suggested Courses", onTap: () {
                          Navigator.pushNamed(context, "/courses");
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (message.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    blurRadius: 4,
                    color: Colors.black26,
                  )
                ],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- Progress Game ----------------
  Widget buildProgressGame(double ballX) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text("Progress Game",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Colors.blueAccent, Colors.greenAccent],
                  ),
                ),
              ),
              Positioned(
                left: ballX,
                bottom: 20,
                child: const Text("⚽", style: TextStyle(fontSize: 32)),
              ),
              Positioned(
                left: ballX - 40,
                bottom: 20,
                child: const Text("🐱", style: TextStyle(fontSize: 32)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- Progress Bar ----------------
  Widget buildProgress(String label, int value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label: $value"),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: value / totalQuestions,
          color: color,
          backgroundColor: Colors.grey.shade300,
          minHeight: 8,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // ---------------- Result Box ----------------
  Widget resultBox(String title, String value,
      {String? buttonText, VoidCallback? onTap}) {
    return Container(
      width: 80,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.blue, fontSize: 16)),
          if (buttonText != null && onTap != null) ...[
            const SizedBox(height: 4),
            ElevatedButton(onPressed: onTap, child: Text(buttonText)),
          ]
        ],
      ),
    );
  }
}

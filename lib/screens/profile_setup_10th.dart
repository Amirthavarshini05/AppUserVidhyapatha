import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ProfileSetup10th extends StatefulWidget {
  final Function(String route)? onNavigate;

  const ProfileSetup10th({Key? key, this.onNavigate}) : super(key: key);

  @override
  State<ProfileSetup10th> createState() => _ProfileSetup10thState();
}

class _ProfileSetup10thState extends State<ProfileSetup10th> {
  final _formKey = GlobalKey<FormState>();

  String medium = '';
  String compulsoryLanguage = '';
  List<String> selectedSubjects = [];
  Map<String, String> marks = {};
  String interest = '';
  String ambition = '';
  String otherAmbition = '';

  final List<String> compulsorySubjects = [
    "General English",
    "Mathematics",
    "Social Science",
    "Economics, Disaster Management and Road Safety Education",
    "Science",
  ];

  final List<String> additionalSubjects = [
    "Computer Science", "Sanskrit", "Dogri", "Bhoti", "Punjabi",
    "Persian", "Kashmiri", "Arabic", "Urudu", "Hindi",
  ];

  final List<String> interestSubjects = [
    "Science", "Mathematics", "SocialScience", "Languages",
    "ComputerScience", "Arts", "Commerce",
  ];

  final List<String> ambitionOptions = [
    "Doctor", "Engineer", "Teacher", "Scientist", "Lawyer",
    "Artist", "Entrepreneur", "Others",
  ];

  void toggleSubject(String subject) {
    setState(() {
      if (selectedSubjects.contains(subject)) {
        selectedSubjects.remove(subject);
        marks.remove(subject);
      } else {
        selectedSubjects.add(subject);
      }
    });
  }

  Future<void> handleFinish() async {
    if (medium.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select a medium of study")));
      return;
    }
    if (compulsoryLanguage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select a compulsory language")));
      return;
    }

    final allSubjects = [compulsoryLanguage, ...compulsorySubjects, ...selectedSubjects];
    for (var subj in allSubjects) {
      if (!marks.containsKey(subj) || marks[subj]!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Please enter marks for $subj")));
        return;
      }
    }

    if (interest.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select your interest subject")));
      return;
    }

    if (ambition.isEmpty || (ambition == "Others" && otherAmbition.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select your ambition")));
      return;
    }

    final finalAmbition = ambition == "Others" ? otherAmbition : ambition;
    final profileData = {
      "medium": medium,
      "compulsoryLanguage": compulsoryLanguage,
      "selectedSubjects": selectedSubjects,
      "marks": marks,
      "interest": interest,
      "ambition": finalAmbition,
    };

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile10th', jsonEncode(profileData));

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("10th details saved!")));

    widget.onNavigate?.call('/aptitude-landing');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile Setup – 10th Details")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Medium
              DropdownButtonFormField<String>(
                value: medium.isEmpty ? null : medium,
                decoration: InputDecoration(
                  labelText: "Medium of Study *",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: ["Urdu", "English", "Hindi", "Kashmiri", "Dogri"]
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) => setState(() => medium = v ?? ''),
              ),
              SizedBox(height: 12),

              // Compulsory Language
              DropdownButtonFormField<String>(
                value: compulsoryLanguage.isEmpty ? null : compulsoryLanguage,
                decoration: InputDecoration(
                  labelText: "First Compulsory Language *",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: ["Urdu", "Hindi", "Kashmiri", "Dogri"]
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (v) => setState(() => compulsoryLanguage = v ?? ''),
              ),
              SizedBox(height: 12),

              // Optional Subjects
              Text("Select Your Optional Subjects"),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: additionalSubjects.map((subj) {
                  final selected = selectedSubjects.contains(subj);
                  return ChoiceChip(
                    label: Text(subj),
                    selected: selected,
                    onSelected: (_) => toggleSubject(subj),
                    selectedColor: Colors.green[600],
                  );
                }).toList(),
              ),
              SizedBox(height: 12),

              // Marks Inputs
              ...([compulsoryLanguage, ...compulsorySubjects, ...selectedSubjects]
                      .where((s) => s.isNotEmpty))
                  .map((subj) => Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: TextFormField(
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                              labelText: "$subj Marks",
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12))),
                          onChanged: (v) => marks[subj] = v,
                        ),
                      ))
                  .toList(),

              SizedBox(height: 12),
              // Interest
              DropdownButtonFormField<String>(
                value: interest.isEmpty ? null : interest,
                decoration: InputDecoration(
                  labelText: "Your Interest Subject *",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: interestSubjects
                    .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                    .toList(),
                onChanged: (v) => setState(() => interest = v ?? ''),
              ),
              SizedBox(height: 12),

              // Ambition
              DropdownButtonFormField<String>(
                value: ambition.isEmpty ? null : ambition,
                decoration: InputDecoration(
                  labelText: "Your Ambition *",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: ambitionOptions
                    .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                    .toList(),
                onChanged: (v) => setState(() => ambition = v ?? ''),
              ),
              SizedBox(height: 12),

              // Other Ambition
              if (ambition == "Others")
                TextFormField(
                  decoration: InputDecoration(
                    labelText: "Please specify your ambition",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (v) => otherAmbition = v,
                ),
              SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: handleFinish,
                  child: Text("Save & Finish"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

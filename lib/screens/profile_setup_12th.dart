import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ProfileSetup12th extends StatefulWidget {
  final Function(String route)? onNavigate;

  const ProfileSetup12th({Key? key, this.onNavigate}) : super(key: key);

  @override
  State<ProfileSetup12th> createState() => _ProfileSetup12thState();
}

class _ProfileSetup12thState extends State<ProfileSetup12th> {
  final _formKey = GlobalKey<FormState>();

  String medium = '';
  String compulsoryLanguage = '';
  List<Map<String, String>> selectedSubjects = [];
  String interest = '';
  String ambition = '';
  String otherAmbition = '';

  final List<String> allSubjects = [
    "English", "Physics", "Chemistry", "Mathematics", "Biology",
    "Computer Science", "Human Development", "Clothing for the Family",
    "Extension Education", "Business Studies", "Accountancy", "Economics",
    "Business Maths", "Computer Application",
  ];

  final List<String> interestSubjects = [
    "Science", "Mathematics", "SocialScience", "Languages",
    "ComputerScience", "Arts", "Commerce",
  ];

  final List<String> ambitionOptions = [
    "Doctor", "Engineer", "Teacher", "Scientist", "Lawyer",
    "Artist", "Entrepreneur", "Others",
  ];

  void toggleSubject(String subjName) {
    setState(() {
      if (selectedSubjects.any((s) => s['name'] == subjName)) {
        selectedSubjects.removeWhere((s) => s['name'] == subjName);
      } else {
        selectedSubjects.add({'name': subjName, 'marks': ''});
      }
    });
  }

  void updateMarks(int index, String value) {
    setState(() {
      selectedSubjects[index]['marks'] = value;
    });
  }

  Future<void> handleFinish() async {
    if (medium.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select a medium")));
      return;
    }
    if (compulsoryLanguage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select a compulsory language")));
      return;
    }
    if (interest.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select your interest")));
      return;
    }
    if (ambition.isEmpty || (ambition == "Others" && otherAmbition.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select your ambition")));
      return;
    }

    for (var subj in selectedSubjects) {
      if (subj['marks'] == null || subj['marks']!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Please enter marks for ${subj['name']}")));
        return;
      }
    }

    final finalAmbition = ambition == "Others" ? otherAmbition : ambition;
    final dataToSave = {
      "medium": medium,
      "compulsoryLanguage": compulsoryLanguage,
      "selectedSubjects": selectedSubjects,
      "interest": interest,
      "ambition": finalAmbition,
    };

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile12th', jsonEncode(dataToSave));

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("12th profile details saved!")));

    // Navigate to next page using App's navigation
    widget.onNavigate?.call('/aptitude-landing');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile Setup – 12th Details")),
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
                items: ["English", "Urdu", "Hindi", "Kashmiri", "Dogri"]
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
                children: allSubjects.map((subj) {
                  final selected =
                      selectedSubjects.any((s) => s['name'] == subj);
                  return ChoiceChip(
                    label: Text(subj),
                    selected: selected,
                    onSelected: (_) => toggleSubject(subj),
                    selectedColor: Colors.green[600],
                  );
                }).toList(),
              ),
              SizedBox(height: 12),

              // Marks
              ...selectedSubjects.map((subj) {
                final index = selectedSubjects.indexOf(subj);
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "${subj['name']} Marks",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (v) => updateMarks(index, v),
                  ),
                );
              }).toList(),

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

              // Other ambition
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
                  child: Text("Save & Continue"),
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

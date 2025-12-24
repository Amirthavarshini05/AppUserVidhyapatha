import 'package:flutter/material.dart';
import 'Roadmap_page.dart';

// --- MOCK DATA ---
final Map<String, List<Map<String, String>>> mockCareerData = {
  "Arts & Humanities": [
    {"title": "Journalist/Editor", "details": "Mass Communication and Literature"},
    {"title": "Public Relations Specialist", "details": "Mass Communication or Sociology"},
  ],
  "Science": [
    {"title": "Research Scientist", "details": "Biochemistry, Botany, Chemistry, and Physics"},
    {"title": "Data Analyst/Programmer", "details": "Computer Applications, Statistics, and Mathematics"},
  ],
  "Engineering": [
    {"title": "Software Developer/IT Specialist", "details": "Computer Engineering"},
    {"title": "Civil/Mechanical/Electrical Engineer", "details": "Civil, Mechanical, and Electrical Engineering"},
  ],
  "Law": [
    {"title": "Lawyer", "details": "Constitution, Legal Studies"},
  ],
};

class CareerPathwaysScreen extends StatefulWidget {
  @override
  _CareerPathwaysScreenState createState() => _CareerPathwaysScreenState();
}

class _CareerPathwaysScreenState extends State<CareerPathwaysScreen> {
  String activeTab = mockCareerData.keys.first;
  String searchQuery = "";

  List<Map<String, String>> get filteredCareers {
    var careers = mockCareerData[activeTab] ?? [];
    if (searchQuery.isEmpty) return careers;
    return careers
        .where((c) => c['title']!.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }

  void goToRoadmap(Map<String, String> career) {
    String courseName = career['details']!.contains("Computer Engineering")
        ? "Computer Engineering"
        : career['title']!;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoadmapScreen(courseName: courseName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 40, horizontal: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.indigo.shade600, Colors.blue.shade500]),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("🚀", style: TextStyle(fontSize: 40)),
                    SizedBox(width: 8),
                    Text("Career Pathways for You",
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  "Explore potential job roles and career growth opportunities.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.blue.shade100),
                ),
              ],
            ),
          ),

          // Tabs
          Container(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: mockCareerData.keys.map((tab) {
                  bool isActive = tab == activeTab;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(tab),
                      selected: isActive,
                      onSelected: (_) => setState(() => activeTab = tab),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: "Search careers...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) => setState(() => searchQuery = val),
            ),
          ),

          // Career List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: filteredCareers.length,
              itemBuilder: (context, idx) {
                var career = filteredCareers[idx];
                return GestureDetector(
                  onTap: () => goToRoadmap(career),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 12),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 4)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(career['title']!,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.indigo.shade700)),
                        SizedBox(height: 4),
                        Text(career['details']!,
                            style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

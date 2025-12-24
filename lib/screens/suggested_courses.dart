import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SuggestedCourses extends StatefulWidget {
  final String userId;
  final String qualification;

  const SuggestedCourses({
    required this.userId,
    required this.qualification,
    Key? key,
  }) : super(key: key);

  @override
  State<SuggestedCourses> createState() => _SuggestedCoursesState();
}

class _SuggestedCoursesState extends State<SuggestedCourses> {
  String selectedFilter = "interest";
  String demandFilter = "";
  String streamFilter = "";
  String careerFilter = "";
  String? expandedId;
  bool isLoading = true;

  List<dynamic> recommendedCourses = [];

  final List<String> streamOptions = [
    "Arts & Science",
    "Engineering",
    "Medical",
    "Applied Science",
    "Teacher Training"
  ];

  final List<String> careerOptions = [
    "Software Engineer",
    "Frontend Developer",
    "Backend Developer",
    "Data Scientist",
    "Doctor",
    "Nurse",
    "Teacher",
  ];

  final Map<String, String> careerIdToName = {
    "68cc12fdd4cee0d4b5ad14e9": "Software Engineer",
    "68cc12f8d4cee0d4b5ad14e8": "Frontend Developer",
    "1": "Backend Developer",
    "4": "Data Scientist",
  };

  @override
  void initState() {
    super.initState();
    fetchCourses();
  }

  Future<void> fetchCourses([String filterType = "interest"]) async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse(
          'http://127.0.0.1:8000/course/${widget.userId}?qualification=${widget.qualification}',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final courses = filterType == "interest"
            ? data['my_course']
            : data['eligible_course'];

        setState(() {
          recommendedCourses = courses;
        });
      } else {
        setState(() => recommendedCourses = []);
      }
    } catch (e) {
      debugPrint("Error fetching courses: $e");
      setState(() => recommendedCourses = []);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void handleFilterChange(String filter) {
    setState(() {
      selectedFilter = filter;
      demandFilter = "";
      streamFilter = "";
      careerFilter = "";
    });
    fetchCourses(filter);
  }

  List<dynamic> getFilteredCourses() {
    return recommendedCourses.where((course) {
      bool matches = true;

      if (demandFilter == "high") {
        matches = matches && course['demand'] == 1;
      }

      if (streamFilter.isNotEmpty) {
        matches = matches && course['stream'] == streamFilter;
      }

      if (careerFilter.isNotEmpty) {
        matches = matches &&
            course['careerId'] != null &&
            course['careerId']
                .any((id) => careerIdToName[id.toString()] == careerFilter);
      }

      return matches;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    var filteredCourses = getFilteredCourses();
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo.shade600, Colors.blue.shade400],
                ),
              ),
              child: Column(
                children: const [
                  Text(
                    "Suggested Courses for You",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Explore courses based on your qualification and interests.",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                    textAlign: TextAlign.center,
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Filter buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildToggleButton("Based on My Interests", "interest"),
                const SizedBox(width: 12),
                _buildToggleButton("All Eligible Courses", "all"),
              ],
            ),
            const SizedBox(height: 16),

            // Dropdown filters
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildDropdown(
                      "Demand", ["", "high"], demandFilter,
                      (val) => setState(() => demandFilter = val!)),
                  _buildDropdown(
                      "Streams", ["", ...streamOptions], streamFilter,
                      (val) => setState(() => streamFilter = val!)),
                  _buildDropdown(
                      "Careers", ["", ...careerOptions], careerFilter,
                      (val) => setState(() => careerFilter = val!)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Courses Grid
            isLoading
                ? const CircularProgressIndicator()
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: filteredCourses.isEmpty
                        ? const Text("No courses found")
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isWide ? 2 : 1,
                              childAspectRatio: 0.85,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: filteredCourses.length,
                            itemBuilder: (_, i) =>
                                _buildCourseCard(filteredCourses[i]),
                          ),
                  ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleButton(String title, String key) {
    bool selected = selectedFilter == key;
    return ElevatedButton(
      onPressed: () => handleFilterChange(key),
      style: ElevatedButton.styleFrom(
        backgroundColor: selected ? Colors.indigo : Colors.white,
        foregroundColor: selected ? Colors.white : Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: Text(title),
    );
  }

  Widget _buildDropdown(
      String label,
      List<String> options,
      String value,
      ValueChanged<String?> onChanged) {
    return DropdownButton<String>(
      value: value.isEmpty ? "" : value,
      hint: Text(label),
      items: options
          .map((v) => DropdownMenuItem(
                value: v,
                child: Text(v.isEmpty ? "All" : v),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildCourseCard(dynamic course) {
    bool expanded = expandedId == course['_id'] || expandedId == course['id'];

    return GestureDetector(
      onTap: () => setState(
          () => expandedId = expanded ? null : (course['_id'] ?? course['id'])),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (course['demand'] == 1)
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12)),
                  child: const Text("✅ Demand",
                      style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
            const SizedBox(height: 4),
            Text(course['course'] ?? course['title'],
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text("Stream: ${course['stream'] ?? 'N/A'}"),
          ],
        ),
      ),
    );
  }
}

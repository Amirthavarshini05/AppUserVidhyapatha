/*import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class Examinations extends StatefulWidget {
  final SupabaseClient supabase;

  const Examinations({Key? key, required this.supabase}) : super(key: key);

  @override
  State<Examinations> createState() => _ExaminationsState();
}

class _ExaminationsState extends State<Examinations> {
  bool checking = true;
  bool canAccess = false;

  List<Map<String, dynamic>> exams = [];
  Map<String, dynamic> userData = {
    "age": null,
    "qual": null,
    "stream": null,
    "locations": []
  };

  String searchName = '';
  String filterType = 'Eligible';
  Map<String, dynamic>? selectedExam;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => checking = true);
    try {
      final email = await _getUserEmail();
      if (email == null) {
        setState(() => checking = false);
        return;
      }

      // Fetch main profile
      final mainProfileResp = await widget.supabase
          .from('profiles')
          .select('dob, qualification')
          .eq('email', email)
          .maybeSingle()
          .execute();

      final mainProfile = mainProfileResp.data;
      if (mainProfile == null) {
        setState(() {
          canAccess = false;
          checking = false;
        });
        return;
      }

      setState(() => canAccess = true);

      // Determine qualification
      String derivedQual = '10th';
      if (mainProfile['qualification'] != null &&
          mainProfile['qualification'].toString().contains('12')) {
        derivedQual = '12th';
      }

      String? derivedStream;
      List<String> userLocs = [];

      if (derivedQual == '12th') {
        final profile12Resp = await widget.supabase
            .from('12th_profile_data')
            .select('stream, preferred_locations')
            .eq('email', email)
            .maybeSingle()
            .execute();

        final profile12 = profile12Resp.data;
        if (profile12 != null) {
          derivedStream = profile12['stream']?.toString().toUpperCase();
          if (profile12['preferred_locations'] != null) {
            userLocs = (profile12['preferred_locations'] as String)
                .split(',')
                .map((e) => e.trim())
                .toList();
          }
        }
      } else {
        final profile10Resp = await widget.supabase
            .from('10th_profile_data')
            .select('preferred_locations')
            .eq('email', email)
            .maybeSingle()
            .execute();
        final profile10 = profile10Resp.data;
        if (profile10 != null && profile10['preferred_locations'] != null) {
          userLocs = (profile10['preferred_locations'] as String)
              .split(',')
              .map((e) => e.trim())
              .toList();
        }
      }

      // Calculate age
      int? age;
      if (mainProfile['dob'] != null) {
        DateTime dob = DateTime.parse(mainProfile['dob']);
        DateTime today = DateTime.now();
        age = today.year - dob.year;
        if (today.month < dob.month ||
            (today.month == dob.month && today.day < dob.day)) {
          age--;
        }
      }

      setState(() {
        userData = {
          "age": age,
          "qual": derivedQual,
          "stream": derivedStream,
          "locations": userLocs
        };
      });

      // Fetch exams
      final examsResp = await widget.supabase
          .from('examinations')
          .select()
          .order('exam_date', ascending: true)
          .execute();

      setState(() {
        exams = List<Map<String, dynamic>>.from(examsResp.data ?? []);
      });
    } catch (e) {
      print("Error fetching data: $e");
    } finally {
      setState(() => checking = false);
    }
  }

  Future<String?> _getUserEmail() async {
    // Simulate session storage using local storage or shared preferences
    return null; // Replace with actual session logic
  }

  List<Map<String, dynamic>> get filteredExams {
    return exams.where((exam) {
      // Search filter
      if (!exam['name'].toString().toLowerCase().contains(searchName.toLowerCase()) &&
          !(exam['short_name']?.toString().toLowerCase().contains(searchName.toLowerCase()) ?? false)) {
        return false;
      }

      // Location filter
      String examRegion = exam['region'] ?? 'India';
      if (examRegion != 'India' &&
          userData['locations'] != null &&
          (userData['locations'] as List<String>).isNotEmpty) {
        if (!(userData['locations'] as List<String>)
            .map((e) => e.toLowerCase())
            .contains(examRegion.toLowerCase())) {
          return false;
        }
      } else if (examRegion != 'India') return false;

      // Eligibility filter
      if (filterType == 'Eligible') {
        if (userData['qual'] == '10th' &&
            (exam['qual_level'] == '12th' || exam['qual_level'] == 'Graduate')) {
          return false;
        }
        if (userData['qual'] == '12th' && userData['stream'] != null) {
          if (exam['allowed_streams'] != null && (exam['allowed_streams'] as List).isNotEmpty) {
            final allowedUpper =
                (exam['allowed_streams'] as List).map((s) => s.toString().toUpperCase()).toList();

            bool isStreamMatch = allowedUpper.contains(userData['stream']);
            if (userData['stream'] == 'PCMB') {
              if (allowedUpper.contains('PCM') ||
                  allowedUpper.contains('PCB') ||
                  allowedUpper.contains('PCMB') ||
                  allowedUpper.contains('SCIENCE')) {
                isStreamMatch = true;
              }
            }
            if (!isStreamMatch) return false;
          }
        }
        // Age max
        if (userData['age'] != null && exam['max_age'] != null) {
          if (userData['age'] > exam['max_age']) return false;
        }
      }

      return true;
    }).toList();
  }

  String getStatus(Map<String, dynamic> exam) {
    if (userData['qual'] == '10th' &&
        (exam['qual_level'] == '12th' || exam['qual_level'] == 'Graduate')) {
      return "Future Goal";
    }
    if (userData['qual'] == '12th' && exam['qual_level'] == 'Graduate') {
      return "Future Goal";
    }
    if (userData['age'] != null && exam['min_age'] != null && userData['age'] < exam['min_age']) {
      return "Eligible in ${exam['min_age'] - userData['age']} yrs";
    }
    DateTime now = DateTime.now();
    DateTime start = DateTime.parse(exam['application_start']);
    DateTime end = DateTime.parse(exam['application_end']);
    if (now.isBefore(start)) return "Upcoming";
    if (now.isAfter(end)) return "Closed";
    return "Applications Open";
  }

  @override
  Widget build(BuildContext context) {
    if (checking) return const Center(child: CircularProgressIndicator());

    if (!canAccess) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            child: const Text("Go to Profile"),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Entrance Exams")),
      body: Column(
        children: [
          // Search & Filter
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: "Search exams...",
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => setState(() => searchName = val),
                  ),
                ),
                const SizedBox(width: 8),
                ToggleButtons(
                  children: const [Text("For Me"), Text("All Exams")],
                  isSelected: [filterType == 'Eligible', filterType == 'All'],
                  onPressed: (i) => setState(() => filterType = i == 0 ? 'Eligible' : 'All'),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredExams.isEmpty
                ? Center(
                    child: TextButton(
                      onPressed: () => setState(() => filterType = 'All'),
                      child: const Text("View all"),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: filteredExams.length,
                    itemBuilder: (context, index) {
                      final exam = filteredExams[index];
                      return GestureDetector(
                        onTap: () => setState(() => selectedExam = exam),
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(exam['short_name'] ?? exam['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(exam['provider'] ?? '', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                const Spacer(),
                                Text(getStatus(exam), style: const TextStyle(fontSize: 12, color: Colors.blue)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      // Detailed Modal
      bottomSheet: selectedExam != null
          ? SizedBox(
              height: 400,
              child: Card(
                margin: EdgeInsets.zero,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    ListTile(
                      title: Text(selectedExam!['name']),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => selectedExam = null),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SingleChildScrollView(
                          child: Text(selectedExam!['description'] ?? ""),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}*/

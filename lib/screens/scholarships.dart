/*import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class ScholarshipsPage extends StatefulWidget {
  final SupabaseClient supabase;
  const ScholarshipsPage({super.key, required this.supabase});

  @override
  State<ScholarshipsPage> createState() => _ScholarshipsPageState();
}

class _ScholarshipsPageState extends State<ScholarshipsPage> {
  bool checking = true;
  bool canAccess = false;

  Map<String, dynamic> userData = {
    'qual': null,
    'locations': [],
    'firstPref': null,
  };

  List<dynamic> scholarships = [];
  List<dynamic> filteredList = [];

  String searchTerm = "";
  String filterType = "All Types";
  String filterGender = "All Genders";
  String filterCategory = "All Categories";

  Map<String, dynamic>? selectedSch;

  @override
  void initState() {
    super.initState();
    initData();
  }

  Future<void> initData() async {
    try {
      final email = await widget.supabase.auth.currentUser?.email;

      if (email == null) {
        setState(() => checking = false);
        return;
      }

      // 1. Fetch Profile
      final profileResponse = await widget.supabase
          .from('profiles')
          .select('qualification')
          .eq('email', email)
          .maybeSingle();

      if (profileResponse.error != null || profileResponse.data == null) {
        setState(() => canAccess = false);
      } else {
        setState(() => canAccess = true);

        String derivedQual = "10th";
        final qual = profileResponse.data['qualification'];
        if (qual != null && qual.contains('12')) derivedQual = "12th";

        // 2. Fetch Preferred Locations
        List<String> userLocs = [];
        String? firstLocation;

        final table = derivedQual == "12th" ? "12th_profile_data" : "10th_profile_data";
        final prefResponse = await widget.supabase
            .from(table)
            .select('preferred_locations')
            .eq('email', email)
            .maybeSingle();

        if (prefResponse.data != null && prefResponse.data['preferred_locations'] != null) {
          final locData = prefResponse.data['preferred_locations'];
          if (locData is List) {
            userLocs = locData.map((e) => e.toString()).toList();
          } else {
            userLocs = locData.toString().split(',').map((s) => s.trim()).toList();
          }
          if (userLocs.isNotEmpty) firstLocation = userLocs[0];
        }

        userData = {
          'qual': derivedQual,
          'locations': userLocs,
          'firstPref': firstLocation,
        };

        // 3. Fetch Scholarships
        final schResponse = await widget.supabase
            .from('scholarships')
            .select('*')
            .order('deadline', ascending: true)
            .execute();

        scholarships = schResponse.data ?? [];
      }
    } catch (e) {
      print(e);
    } finally {
      filterScholarships();
      setState(() => checking = false);
    }
  }

  void filterScholarships() {
    List<dynamic> result = [...scholarships];

    // SEARCH
    if (searchTerm.isNotEmpty) {
      result = result.where((s) {
        final name = (s['name'] ?? '').toString().toLowerCase();
        final provider = (s['provider'] ?? '').toString().toLowerCase();
        return name.contains(searchTerm.toLowerCase()) ||
            provider.contains(searchTerm.toLowerCase());
      }).toList();
    }

    // TYPE
    if (filterType != "All Types") {
      result = result.where((s) => s['type'] == filterType).toList();
    }

    // GENDER
    if (filterGender != "All Genders") {
      result = result.where((s) =>
          s['gender'] != null &&
          (s['gender'] == filterGender || s['gender'] == "Any")).toList();
    }

    // CATEGORY
    if (filterCategory != "All Categories") {
      result = result.where((s) =>
          s['category'] != null &&
          ((s['category'] is List
                  ? s['category'].contains(filterCategory)
                  : s['category'].toString().contains(filterCategory)) ||
              s['category'].toString().contains("Any"))).toList();
    }

    // LOCATION
    result = result.where((s) {
      final region = (s['region'] ?? 'India').toString().toLowerCase();
      if (region == 'india') return true;
      if (userData['locations'].isNotEmpty) {
        return userData['locations']
            .any((loc) => loc.toString().toLowerCase() == region);
      }
      return false;
    }).toList();

    // PRIORITY SORT
    if (userData['firstPref'] != null) {
      final pref = userData['firstPref'].toString().toLowerCase();
      final now = DateTime.now();

      result.sort((a, b) {
        final regionA = (a['region'] ?? 'India').toString().toLowerCase();
        final regionB = (b['region'] ?? 'India').toString().toLowerCase();

        final isOpenA = DateTime.parse(a['deadline']).isAfter(now);
        final isOpenB = DateTime.parse(b['deadline']).isAfter(now);

        if (isOpenA && !isOpenB) return -1;
        if (!isOpenA && isOpenB) return 1;

        final isPrefA = regionA == pref;
        final isPrefB = regionB == pref;

        if (isPrefA && !isPrefB) return -1;
        if (!isPrefA && isPrefB) return 1;

        return 0;
      });
    }

    setState(() => filteredList = result);
  }

  Map<String, dynamic> getStatus(String dateStr) {
    final now = DateTime.now();
    final end = DateTime.parse(dateStr);
    final diff = end.difference(now).inDays;

    if (diff < 0) {
      return {'text': 'Closed', 'color': Colors.grey};
    }
    if (diff <= 30) {
      return {'text': 'Closing in $diff days', 'color': Colors.red};
    }
    return {'text': 'Open', 'color': Colors.green};
  }

  @override
  Widget build(BuildContext context) {
    if (checking) return const SizedBox.shrink();

    if (!canAccess) {
      return Scaffold(
        body: Center(
          child: AlertDialog(
            title: const Text("Profile Incomplete"),
            content: const Text("Please complete your profile to view scholarships."),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pushNamed(context, "/profile"),
                  child: const Text("Go to Profile"))
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Scholarships")),
      body: Column(
        children: [
          // FILTERS
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: "Search"),
                  onChanged: (v) {
                    setState(() => searchTerm = v);
                    filterScholarships();
                  },
                ),
                Row(
                  children: [
                    DropdownButton<String>(
                      value: filterType,
                      items: const [
                        DropdownMenuItem(value: "All Types", child: Text("All Types")),
                        DropdownMenuItem(value: "Merit", child: Text("Merit")),
                        DropdownMenuItem(value: "Means", child: Text("Means")),
                        DropdownMenuItem(value: "Minority", child: Text("Minority")),
                        DropdownMenuItem(value: "Gender", child: Text("Gender")),
                        DropdownMenuItem(value: "Disability", child: Text("Disability")),
                      ],
                      onChanged: (v) {
                        setState(() => filterType = v!);
                        filterScholarships();
                      },
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: filterGender,
                      items: const [
                        DropdownMenuItem(value: "All Genders", child: Text("All Genders")),
                        DropdownMenuItem(value: "Female", child: Text("Female")),
                        DropdownMenuItem(value: "Any", child: Text("Any")),
                      ],
                      onChanged: (v) {
                        setState(() => filterGender = v!);
                        filterScholarships();
                      },
                    ),
                  ],
                )
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final s = filteredList[index];
                final status = getStatus(s['deadline']);

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(s['name']),
                    subtitle: Text("${s['provider']} • ${s['amount_benefit']}"),
                    trailing: Text(
                      status['text'],
                      style: TextStyle(color: status['color']),
                    ),
                    onTap: () {
                      setState(() => selectedSch = s);
                      showDialog(
                          context: context,
                          builder: (_) => ScholarshipModal(scholarship: s));
                    },
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

class ScholarshipModal extends StatelessWidget {
  final Map<String, dynamic> scholarship;
  const ScholarshipModal({super.key, required this.scholarship});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(scholarship['name']),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Provider: ${scholarship['provider']}"),
            Text("Type: ${scholarship['type']}"),
            Text("Deadline: ${DateFormat.yMMMd().format(DateTime.parse(scholarship['deadline']))}"),
            Text("Amount: ${scholarship['amount_benefit']}"),
            Text("Eligibility: ${scholarship['eligibility_details']}"),
            Text("Documents: ${(scholarship['documents_needed'] as List?)?.join(', ') ?? '-'}"),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        ),
      ],
    );
  }
}*/

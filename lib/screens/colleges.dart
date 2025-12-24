import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class College {
  final String id;
  final String name;
  final String address;
  final String stream;
  final String medium;
  final List<dynamic>? degrees;
  final Map<String, dynamic>? cutoff;
  final String? type;
  final String? contact;
  final String? email;
  final double? distance;

  College({
    required this.id,
    required this.name,
    required this.address,
    required this.stream,
    required this.medium,
    this.degrees,
    this.cutoff,
    this.type,
    this.contact,
    this.email,
    this.distance,
  });

  factory College.fromJson(Map<String, dynamic> json) {
    return College(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      stream: json['stream'] ?? '',
      medium: json['medium'] ?? '',
      degrees: json['degrees'] ?? [],
      cutoff: json['cutoff'] ?? {},
      type: json['type'] ?? '',
      contact: json['contact']?.join(", ") ?? '',
      email: json['email']?.join(", ") ?? '',
      distance: json['distance_km'] != null
          ? double.tryParse(json['distance_km'].toString())
          : null,
    );
  }
}

class CollegesScreen extends StatefulWidget {
  final String userId;

  const CollegesScreen({required this.userId, super.key});

  @override
  _CollegesScreenState createState() => _CollegesScreenState();
}

class _CollegesScreenState extends State<CollegesScreen> {
  List<College> colleges = [];
  String search = '';
  String stream = '';
  String medium = '';
  College? selectedCollege;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchColleges();
  }

  Future<void> fetchColleges() async {
    final url = Uri.parse('http://localhost:8000/eligible-colleges/${widget.userId}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          colleges = data.map((e) => College.fromJson(e)).toList();
          loading = false;
        });
      } else {
        print('Failed to fetch colleges: ${response.body}');
        setState(() => loading = false);
      }
    } catch (e) {
      print('Error fetching colleges: $e');
      setState(() => loading = false);
    }
  }

  List<College> get filteredColleges {
    return colleges.where((college) {
      return college.name.toLowerCase().contains(search.toLowerCase()) &&
          (stream.isEmpty || college.stream == stream) &&
          (medium.isEmpty || college.medium == medium);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Suggested Colleges"),
        backgroundColor: Colors.indigo.shade600,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Search and Filters
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: 250,
                          child: TextField(
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search),
                              hintText: "Search colleges...",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onChanged: (val) => setState(() => search = val),
                          ),
                        ),
                        DropdownButton<String>(
                          value: stream.isEmpty ? null : stream,
                          hint: const Text("Stream"),
                          items: colleges
                              .map((c) => c.stream)
                              .toSet()
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  ))
                              .toList(),
                          onChanged: (val) => setState(() => stream = val ?? ''),
                        ),
                        DropdownButton<String>(
                          value: medium.isEmpty ? null : medium,
                          hint: const Text("Medium"),
                          items: colleges
                              .map((c) => c.medium)
                              .toSet()
                              .map((m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(m),
                                  ))
                              .toList(),
                          onChanged: (val) => setState(() => medium = val ?? ''),
                        ),
                      ],
                    ),
                  ),

                  // Colleges Grid
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: filteredColleges.map((college) {
                        return GestureDetector(
                          onTap: () => setState(() => selectedCollege = college),
                          child: Container(
                            width: 300,
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.shade400,
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                )
                              ],
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  college.name,
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo.shade700),
                                ),
                                const SizedBox(height: 4),
                                Text(college.address,
                                    style: TextStyle(color: Colors.grey.shade600)),
                                const SizedBox(height: 8),
                                Text("Stream: ${college.stream}"),
                                Text("Medium: ${college.medium}"),
                                if (college.distance != null)
                                  Text("Distance: ${college.distance} km"),
                                const Spacer(),
                                ElevatedButton(
                                  onPressed: () =>
                                      setState(() => selectedCollege = college),
                                  child: const Text("View More"),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Overlay Modal
                  if (selectedCollege != null)
                    GestureDetector(
                      onTap: () => setState(() => selectedCollege = null),
                      child: Container(
                        color: Colors.black.withOpacity(0.5),
                        width: double.infinity,
                        height: MediaQuery.of(context).size.height,
                        child: Center(
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.9,
                            height: MediaQuery.of(context).size.height * 0.9,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.topRight,
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => selectedCollege = null),
                                    child: const Icon(Icons.close, size: 30),
                                  ),
                                ),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          selectedCollege!.name,
                                          style: TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.indigo.shade700),
                                        ),
                                        const SizedBox(height: 12),
                                        Text("Address: ${selectedCollege!.address}"),
                                        Text("Stream: ${selectedCollege!.stream}"),
                                        Text("Medium: ${selectedCollege!.medium}"),
                                        Text("Courses: ${selectedCollege!.degrees?.join(", ") ?? "N/A"}"),
                                        if (selectedCollege!.cutoff != null)
                                          Text("Cutoff: ${selectedCollege!.cutoff}"),
                                        if (selectedCollege!.distance != null)
                                          Text("Distance: ${selectedCollege!.distance} km"),
                                        Text("Type: ${selectedCollege!.type ?? "N/A"}"),
                                        Text("Contact: ${selectedCollege!.contact ?? "N/A"}"),
                                        Text("Email: ${selectedCollege!.email ?? "N/A"}"),
                                      ],
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

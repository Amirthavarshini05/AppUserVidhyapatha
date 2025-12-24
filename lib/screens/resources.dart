/*import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EBooksPage extends StatefulWidget {
  final SupabaseClient supabase;
  const EBooksPage({super.key, required this.supabase});

  @override
  State<EBooksPage> createState() => _EBooksPageState();
}

class _EBooksPageState extends State<EBooksPage> {
  String category = "12"; // 12th or College
  String searchSubject = "";
  String searchResource = "";
  String language = "All";

  bool loading = true;
  List<Map<String, dynamic>> subjects = [];
  Map<String, dynamic>? selectedSubject;

  @override
  void initState() {
    super.initState();
    fetchResources();
  }

  

  Future<void> fetchResources() async {
  final SupabaseClient supabase;
  setState(() => loading = true);

  final tableCategory = category == "12" ? "12th" : "College";

  try {
    final data = await supabase
        .from('resource')
        .select()
        .eq('category', tableCategory)
        .order('created_at', ascending: false) as List<dynamic>;

    // Group resources by subject
    final Map<String, Map<String, dynamic>> grouped = {};
    for (var row in data) {
      final subject = row['subjects'] ?? "Unknown";
      if (!grouped.containsKey(subject)) {
        grouped[subject] = {
          'id': subject,
          'title': subject,
          'resources': [],
        };
      }
      grouped[subject]!['resources'].add({
        'id': row['id'],
        'name': row['title'] ?? subject,
        'file': row['data'],
        'description': row['description'],
        'language': row['language']?.toString().trim(),
      });
    }

    setState(() {
      subjects = grouped.values.toList();
      selectedSubject = null;
      loading = false;
    });
  } catch (e) {
    print("Supabase fetch error: $e");
    setState(() => loading = false);
  }
}


  List<Map<String, dynamic>> get filteredSubjects {
    return subjects
        .where((s) =>
            s['title'].toLowerCase().contains(searchSubject.toLowerCase()))
        .toList();
  }

  List<Map<String, dynamic>> get filteredResources {
    if (selectedSubject == null) return [];
    return (selectedSubject!['resources'] as List<dynamic>)
        .where((r) {
          final langMatch = language == "All" ||
              r['language']?.toLowerCase() == language.toLowerCase();
          final searchMatch = r['name']
              .toString()
              .toLowerCase()
              .contains(searchResource.toLowerCase());
          return langMatch && searchMatch;
        })
        .cast<Map<String, dynamic>>()
        .toList();
  }

  Widget buildSubjectCard(Map<String, dynamic> subject) {
    return GestureDetector(
      onTap: () {
        setState(() => selectedSubject = subject);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.indigoAccent,
              child: Text(
                subject['title'][0].toUpperCase(),
                style:
                    const TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              subject['title'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildResourceCard(Map<String, dynamic> resource) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(resource['name']),
        subtitle: Text(resource['description'] ?? ""),
        trailing: Icon(Icons.download),
        onTap: () {
          // Open resource file URL
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📚 Explore E-Books"),
        backgroundColor: Colors.indigo,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (selectedSubject == null)
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: "Search subjects...",
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (val) =>
                                setState(() => searchSubject = val),
                          ),
                        ),
                        const SizedBox(width: 12),
                        DropdownButton<String>(
                          value: category,
                          items: const [
                            DropdownMenuItem(
                                value: "12", child: Text("12th")),
                            DropdownMenuItem(
                                value: "college", child: Text("College")),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => category = val);
                              fetchResources();
                            }
                          },
                        )
                      ],
                    ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: selectedSubject == null
                        ? GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 1),
                            itemCount: filteredSubjects.length,
                            itemBuilder: (context, index) =>
                                buildSubjectCard(filteredSubjects[index]),
                          )
                        : Column(
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                      onPressed: () =>
                                          setState(() => selectedSubject = null),
                                      icon: const Icon(Icons.arrow_back)),
                                  Text(
                                    selectedSubject!['title'],
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold),
                                  )
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      decoration: const InputDecoration(
                                        hintText: "Search resources...",
                                        border: OutlineInputBorder(),
                                      ),
                                      onChanged: (val) =>
                                          setState(() => searchResource = val),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  DropdownButton<String>(
                                    value: language,
                                    items: const [
                                      DropdownMenuItem(
                                          value: "All", child: Text("All")),
                                      DropdownMenuItem(
                                          value: "English",
                                          child: Text("English")),
                                      DropdownMenuItem(
                                          value: "Tamil", child: Text("Tamil")),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => language = val);
                                    },
                                  )
                                ],
                              ),
                              const SizedBox(height: 12),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: filteredResources.length,
                                  itemBuilder: (context, index) =>
                                      buildResourceCard(filteredResources[index]),
                                ),
                              )
                            ],
                          ),
                  )
                ],
              ),
            ),
    );
  }
}*/

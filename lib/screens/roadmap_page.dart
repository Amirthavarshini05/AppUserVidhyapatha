import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// --- ROADMAP DATA ---
final Map<String, Map<String, List<Map<String, dynamic>>>> roadmapData = {
  "Computer Engineering": {
    "Beginner": [
      {
        "title": "Learn C Basics",
        "desc": "Start with programming fundamentals.",
        "videos": ["https://youtu.be/KJgsSFOSQv0"],
        "docs": ["https://www.programiz.com/c-programming"],
        "moreInfo": "C is the foundation of many programming languages..."
      },
      {
        "title": "Intro to Data Structures",
        "desc": "Arrays, Linked Lists, Stacks.",
        "videos": ["https://youtu.be/bum_19loj9A"],
        "docs": ["https://www.geeksforgeeks.org/data-structures/"],
        "moreInfo": "Data structures are the way we organize and store data..."
      }
    ],
    "Intermediate": [
      {
        "title": "Database Systems",
        "desc": "Learn SQL & relational DB.",
        "videos": ["https://youtu.be/27axs9dO7AE"],
        "docs": ["https://www.postgresql.org/docs/"],
        "moreInfo": "Databases store and retrieve large amounts of data..."
      },
      {
        "title": "Operating Systems",
        "desc": "Process management & memory.",
        "videos": ["https://youtu.be/vBURTt97EkA"],
        "docs": ["https://pages.cs.wisc.edu/~remzi/OSTEP/"],
        "moreInfo": "Operating systems manage computer hardware and software..."
      }
    ],
    "Advanced": [
      {
        "title": "Machine Learning",
        "desc": "Intro to AI & ML concepts.",
        "videos": ["https://youtu.be/GwIo3gDZCVQ"],
        "docs": ["https://scikit-learn.org/stable/"],
        "moreInfo": "Machine learning allows systems to learn from data..."
      },
      {
        "title": "Distributed Systems",
        "desc": "Cloud & scalable systems.",
        "videos": ["https://youtu.be/JEIr7Z9K9x0"],
        "docs": ["https://book.mixu.net/distsys/"],
        "moreInfo": "Distributed systems run across multiple machines..."
      }
    ]
  }
};

class RoadmapScreen extends StatefulWidget {
  final String courseName;
  RoadmapScreen({required this.courseName});

  @override
  _RoadmapScreenState createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  Map<String, List<Map<String, dynamic>>> get roadmap =>
      roadmapData[widget.courseName] ?? {};
  Map<String, dynamic>? selectedNode;

  void launchUrlLink(String url) async {
    if (await canLaunch(url)) await launch(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              // Header
              Container(
                height: 80,
                color: Colors.indigo.shade600,
                child: Stack(
                  children: [
                    Center(
                        child: Text("${widget.courseName} Roadmap",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold))),
                    Positioned(
                      left: 16,
                      top: 24,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text("Back"),
                      ),
                    ),
                  ],
                ),
              ),

              // Roadmap content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: roadmap.entries.map((entry) {
                      String level = entry.key;
                      List<Map<String, dynamic>> nodes = entry.value;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("$level Level",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigo.shade700)),
                          SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: nodes.map((node) {
                              return GestureDetector(
                                onTap: () => setState(() => selectedNode = node),
                                child: Container(
                                  width: 180,
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.indigo.shade100),
                                    boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 4)],
                                  ),
                                  child: Text(node['title'],
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.indigo.shade700)),
                                ),
                              );
                            }).toList(),
                          ),
                          SizedBox(height: 24),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),

          // Sidebar for selected node
          if (selectedNode != null)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 300,
                color: Colors.white,
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(selectedNode!['title'],
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.indigo.shade700)),
                        IconButton(
                            onPressed: () => setState(() => selectedNode = null),
                            icon: Icon(Icons.close, color: Colors.red)),
                      ],
                    ),
                    SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(selectedNode!['moreInfo']),
                            SizedBox(height: 12),
                            Text("Documentation:", style: TextStyle(fontWeight: FontWeight.bold)),
                            ...List.generate(selectedNode!['docs'].length, (i) {
                              String doc = selectedNode!['docs'][i];
                              return TextButton(
                                  onPressed: () => launchUrlLink(doc),
                                  child: Text("Doc ${i + 1}"));
                            }),
                            SizedBox(height: 12),
                            Text("Videos:", style: TextStyle(fontWeight: FontWeight.bold)),
                            ...List.generate(selectedNode!['videos'].length, (i) {
                              String video = selectedNode!['videos'][i];
                              return TextButton(
                                  onPressed: () => launchUrlLink(video),
                                  child: Text("Video ${i + 1}"));
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

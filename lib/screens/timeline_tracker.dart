import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TimelineTrackerScreen extends StatefulWidget {
  @override
  State<TimelineTrackerScreen> createState() => _TimelineTrackerScreenState();
}

class _TimelineTrackerScreenState extends State<TimelineTrackerScreen> {
  List<dynamic> upcomingEvents = [];
  String? hoveredDate;
  String? selectedDate;
  bool loading = true;
  String? error;

  final List<Map<String, dynamic>> months = [
    {"name": "January", "month": 0},
    {"name": "February", "month": 1},
    {"name": "March", "month": 2},
    {"name": "April", "month": 3},
    {"name": "May", "month": 4},
    {"name": "June", "month": 5},
    {"name": "July", "month": 6},
    {"name": "August", "month": 7},
    {"name": "September", "month": 8},
    {"name": "October", "month": 9},
    {"name": "November", "month": 10},
    {"name": "December", "month": 11},
  ];

  int currentMonthIndex = DateTime.now().month - 1;
  late int currentYear;

  Map<String, String> dailySummaries = {};

  @override
  void initState() {
    super.initState();
    currentYear = DateTime.now().year;
    fetchEvents();
  }

  Future<void> fetchEvents() async {
    try {
      final res = await http.get(Uri.parse("http://localhost:8000/notification"));
      if (res.statusCode != 200) throw Exception("Failed to fetch events");
      final data = jsonDecode(res.body);
      setState(() {
        upcomingEvents = data;
        dailySummaries = {
          for (var event in data)
            DateFormat('yyyy-MM-dd')
                .format(DateTime.parse(event['date'])): event['title']
        };
      });
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      setState(() => loading = false);
    }
  }

  List<Map<String, dynamic>> getCalendarDays(int year, int month) {
    final firstDay = DateTime(year, month + 1, 1).weekday % 7; // 0=Sun
    final daysInMonth = DateTime(year, month + 2, 0).day;
    final prevMonthDays = DateTime(year, month + 1, 0).day;

    List<Map<String, dynamic>> days = [];

    // Previous month filler
    for (int i = firstDay - 1; i >= 0; i--) {
      days.add({"day": prevMonthDays - i, "isCurrent": false});
    }
    // Current month
    for (int d = 1; d <= daysInMonth; d++) {
      days.add({"day": d, "isCurrent": true});
    }
    // Next month filler
    int nextDay = 1;
    while (days.length % 7 != 0) {
      days.add({"day": nextDay++, "isCurrent": false});
    }
    return days;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return Center(child: CircularProgressIndicator());
    if (error != null) return Center(child: Text(error!));

    final days = getCalendarDays(currentYear, currentMonthIndex);
    final today = DateTime.now();

    String dateKey(int day, bool isCurrent) {
      return isCurrent
          ? '${currentYear}-${(currentMonthIndex + 1).toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}'
          : 'other';
    }

    bool hasEvent(String key) => dailySummaries.containsKey(key);

    Color getDayColor(String key, bool isCurrent, int day) {
      final isToday =
          isCurrent && day == today.day && currentMonthIndex == today.month - 1;
      final isActive = selectedDate == key || hoveredDate == key;
      if (isActive) return Colors.blue.shade600;
      if (isToday) return Colors.blue.shade200;
      if (!isCurrent) return Colors.grey.shade200;
      return Colors.white;
    }

    Color getTextColor(String key, bool isCurrent, int day) {
      final isActive = selectedDate == key || hoveredDate == key;
      final isToday =
          isCurrent && day == today.day && currentMonthIndex == today.month - 1;
      if (isActive) return Colors.white;
      if (hasEvent(key)) return Colors.blue.shade900;
      if (isToday) return Colors.black;
      return Colors.grey.shade500;
    }

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.indigo, Colors.blue]),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("📅", style: TextStyle(fontSize: 32)),
                    SizedBox(width: 8),
                    Text(
                      "Timeline Tracker",
                      style:
                          TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                    )
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  "Stay on top of your events and deadlines with an interactive timeline.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                )
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column - Calendar
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        // Month Selector
                        Wrap(
                          spacing: 4,
                          children: months.map((m) {
                            final idx = m['month'] as int;
                            final selected = currentMonthIndex == idx;
                            return ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  currentMonthIndex = idx;
                                  selectedDate = null;
                                  hoveredDate = null;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: selected ? Colors.blue : Colors.blue.shade100,
                                  foregroundColor: selected ? Colors.white : Colors.blue.shade900),
                              child: Text(m['name']),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 16),
                        // Calendar Grid
                        GridView.count(
                          crossAxisCount: 7,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          childAspectRatio: 1.2,
                          children: [
                            ...["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                                .map((d) => Center(
                                      child: Text(d, style: TextStyle(fontWeight: FontWeight.bold)),
                                    ))
                                .toList(),
                            ...days.map((d) {
                              final day = d['day'] as int;
                              final isCurrent = d['isCurrent'] as bool;
                              final key = dateKey(day, isCurrent);
                              return GestureDetector(
                                onTap: hasEvent(key)
                                    ? () => setState(() => selectedDate = key)
                                    : null,
                                child: Container(
                                  margin: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: getDayColor(key, isCurrent, day),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: hasEvent(key)
                                          ? Colors.blue.shade300
                                          : Colors.grey.shade300,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$day',
                                    style: TextStyle(
                                        color: getTextColor(key, isCurrent, day),
                                        fontWeight: hasEvent(key) ? FontWeight.bold : FontWeight.normal),
                                  ),
                                ),
                              );
                            }).toList()
                          ],
                        ),
                        SizedBox(height: 16),
                        // Daily Summary
                        Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Daily Summary", style: TextStyle(fontWeight: FontWeight.bold)),
                                SizedBox(height: 8),
                                Text(
                                  selectedDate != null && dailySummaries[selectedDate!] != null
                                      ? dailySummaries[selectedDate!]!
                                      : hoveredDate != null && dailySummaries[hoveredDate!] != null
                                          ? dailySummaries[hoveredDate!]!
                                          : "Click a date to see the event",
                                  style: TextStyle(color: Colors.grey.shade700),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  // Right Column - Upcoming Events
                  Expanded(
                    flex: 1,
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("📌 Upcoming Events",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            SizedBox(height: 12),
                            Expanded(
                              child: ListView.builder(
                                itemCount: upcomingEvents.length,
                                itemBuilder: (context, index) {
                                  final e = upcomingEvents[index];
                                  final dateFormatted =
                                      DateFormat('dd MMM yyyy').format(DateTime.parse(e['date']));
                                  return Container(
                                    margin: EdgeInsets.only(bottom: 8),
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border(left: BorderSide(color: Colors.blue)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(e['title'], style: TextStyle(fontWeight: FontWeight.bold)),
                                        Text(dateFormatted, style: TextStyle(fontSize: 12, color: Colors.grey)),
                                        if (e['event_type'] != null)
                                          Container(
                                            margin: EdgeInsets.only(top: 4),
                                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                                color: Colors.blue.shade100,
                                                borderRadius: BorderRadius.circular(8)),
                                            child: Text(e['event_type'],
                                                style: TextStyle(fontSize: 10, color: Colors.blue.shade700)),
                                          ),
                                        if (e['source_name'] != null)
                                          Text("Source: ${e['source_name']}",
                                              style: TextStyle(fontSize: 10, color: Colors.grey)),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

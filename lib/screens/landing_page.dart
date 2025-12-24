import 'package:flutter/material.dart';

class LandingPage extends StatefulWidget {
  final Function(String route) onNavigate;

  const LandingPage({
    Key? key,
    required this.onNavigate,
  }) : super(key: key);

  @override
  _LandingPageState createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  final List<Map<String, dynamic>> features = [
    {
      "title": "Aptitude Test",
      "desc": "Know your strengths & skills.",
      "icon": Icons.book
    },
    {
      "title": "Course Mapping",
      "desc": "Find courses that fit your profile.",
      "icon": Icons.school
    },
    {
      "title": "Top Colleges",
      "desc": "Get details about leading institutions.",
      "icon": Icons.apartment
    },
    {
      "title": "Scholarships",
      "desc": "Discover opportunities to fund your studies.",
      "icon": Icons.emoji_events
    },
  ];

  final List<String> steps = [
    "Take Aptitude Test",
    "Explore Courses",
    "Find Colleges",
    "Eligible Scholarships"
  ];

  final List<Offset> featureOffsets =
      List.generate(4, (_) => Offset.zero);
  final List<bool> dragComplete =
      List.generate(4, (_) => false);

  late AnimationController _heroController;
  late Animation<double> _heroAnimation;

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _heroAnimation = Tween<double>(begin: 0, end: -20).animate(
      CurvedAnimation(parent: _heroController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  Widget buildFeatureCard(int index) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          featureOffsets[index] += details.delta;
        });
      },
      onPanEnd: (_) {
        setState(() {
          featureOffsets[index] = Offset.zero;
          dragComplete[index] = true;
        });
      },
      child: Transform.translate(
        offset: featureOffsets[index],
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFC7CBFF)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                spreadRadius: 2,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(features[index]["icon"],
                  size: 40, color: const Color(0xFF444EE7)),
              const SizedBox(height: 12),
              Text(
                features[index]["title"],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2B2F9E),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                features[index]["desc"],
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: dragComplete[index]
                      ? Colors.green.withOpacity(0.3)
                      : const Color(0xFF444EE7).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  dragComplete[index] ? "✓ Unlocked" : "Drag me",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: dragComplete[index]
                        ? Colors.green[800]
                        : const Color(0xFF444EE7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildStepCard(int index) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF444EE7), Color(0xFF6B74FF)],
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            "${index + 1}",
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 120,
          child: Text(
            steps[index],
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Color(0xFF444EE7), fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF0FF),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HERO
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Unlock Your Future",
                          style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2B2F9E)),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Explore courses, colleges & scholarships with confidence.",
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () =>
                                  widget.onNavigate('/aptitude'),
                              icon: const Icon(Icons.track_changes),
                              label: const Text("🚀 Take the Quiz"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF444EE7),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(24)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: () =>
                                  widget.onNavigate('/signin'),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: Color(0xFF444EE7)),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(24)),
                              ),
                              child: const Text("Sign In"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _heroAnimation,
                      builder: (_, child) => Transform.translate(
                        offset: Offset(0, _heroAnimation.value),
                        child: child,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.network(
                          "https://images.unsplash.com/photo-1522202176988-66273c2fd55f",
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // FEATURES
            Padding(
              padding: const EdgeInsets.all(20),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: features.length,
                itemBuilder: (_, i) => buildFeatureCard(i),
              ),
            ),

            // CTA
            Padding(
              padding: const EdgeInsets.all(40),
              child: ElevatedButton(
                onPressed: () => widget.onNavigate('/signup'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF444EE7),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24)),
                ),
                child: const Text(
                  "Start Now 🚀",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

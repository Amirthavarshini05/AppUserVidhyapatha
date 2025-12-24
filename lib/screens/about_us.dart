import 'package:flutter/material.dart';

class AboutUs extends StatelessWidget {
  const AboutUs({Key? key}) : super(key: key);

  final List<String> offerings = const [
    "Personalized Aptitude Testing to identify your strengths and interests.",
    "A curated database of Suggested Courses tailored to your profile.",
    "Detailed insights into various Career Pathways and industries.",
    "A comprehensive Timeline Tracker to manage your college applications.",
    "A rich library of Resources, including scholarships and college information.",
    "Expert guidance and mentorship programs to support career decisions.",
    "Interactive tools and assessments to help plan your learning journey."
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF2563EB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    "🌟 About Us",
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(
                    width: 600,
                    child: Text(
                      "How we help students shape their future with the right guidance and opportunities.",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Mission Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _section(
                    title: "Our Mission",
                    content:
                        "Our mission is to empower students with the tools and information they need to make "
                        "informed decisions about their education and career paths. We believe that "
                        "everyone deserves a clear and personalized guide to their future.",
                  ),
                  const SizedBox(height: 40),
                  _section(
                    title: "Our Vision",
                    content:
                        "Our vision is to become the leading platform for student guidance and career development, "
                        "where every learner can explore their potential, discover opportunities, and achieve their "
                        "dreams with confidence. We aim to bridge the gap between education and career success "
                        "through innovation, personalized support, and a strong community.",
                  ),
                  const SizedBox(height: 40),

                  // Cards Section
                  LayoutBuilder(
                    builder: (context, constraints) {
                      bool isWide = constraints.maxWidth > 800;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          _card(
                            icon: Icons.people,
                            title: "Who We Are",
                            content:
                                "We are a team of dedicated educators, career counselors, and developers who are passionate "
                                "about helping the next generation succeed. Our platform is designed to be a comprehensive, "
                                "easy-to-use resource for aptitude testing, course exploration, and career planning.",
                            width: isWide ? (constraints.maxWidth / 2 - 16) : constraints.maxWidth,
                          ),
                          _card(
                            icon: Icons.book,
                            title: "What We Offer",
                            contentList: offerings,
                            width: isWide ? (constraints.maxWidth / 2 - 16) : constraints.maxWidth,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Text(
                "© ${DateTime.now().year} Career Website. All rights reserved.",
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Section helper
  Widget _section({required String title, required String content}) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2563EB),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // Card helper
  Widget _card({required IconData icon, required String title, String? content, List<String>? contentList, required double width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Color(0xFF4F46E5)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          content != null
              ? Text(content, style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5))
              : Column(
                  children: contentList!
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.check_circle, color: Color(0xFF2563EB), size: 20),
                              const SizedBox(width: 8),
                              Expanded(child: Text(item, style: const TextStyle(fontSize: 16, color: Colors.black87))),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const BMIApp());
}

class BMIApp extends StatelessWidget {
  const BMIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BMI Tracker',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: const Color(0xFFFFA726),
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFA726),
          surface: Color(0xFF1E1E1E),
        ),
      ),
      home: const BMIScreen(),
    );
  }
}

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  double height = 175;
  double weight = 70;

  double bmi = 0;
  String category = "";
  String suggestion = "";
  Color categoryColor = const Color(0xFFFFA726);

  void calculateBMI() async {
    double h = height / 100;
    double resultBMI = weight / (h * h);

    String cat;
    String sug;
    Color color;

    if (resultBMI < 18.5) {
      cat = "Underweight";
      sug = "You're below the healthy range. Add nutrient-dense meals "
          "(nuts, dairy, lean protein) and consider strength training "
          "to build muscle mass.";
      color = const Color(0xFF42A5F5);
    } else if (resultBMI < 25) {
      cat = "Normal Weight";
      sug = "You're in a healthy range. Keep up balanced meals and "
          "regular activity (150 mins/week) to maintain it.";
      color = const Color(0xFF66BB6A);
    } else if (resultBMI < 30) {
      cat = "Overweight";
      sug = "Slightly above healthy range. Add 30 mins of daily cardio, "
          "cut sugary drinks, and watch portion sizes.";
      color = const Color(0xFFFFA726);
    } else {
      cat = "Obese";
      sug = "Significantly above healthy range. Consider consulting a "
          "doctor or nutritionist, and start with low-impact exercise "
          "like walking or swimming.";
      color = const Color(0xFFEF5350);
    }

    setState(() {
      bmi = resultBMI;
      category = cat;
      suggestion = sug;
      categoryColor = color;
    });

    await FirebaseFirestore.instance.collection("bmi_records").add({
      "weight": weight,
      "height": height,
      "bmi": resultBMI,
      "category": cat,
      "suggestion": sug,
      "date": DateTime.now().toString(),
    });

    debugPrint("Data saved successfully");
  }

  Widget statSelector({
    required String label,
    required double value,
    required String unit,
    required VoidCallback onInc,
    required VoidCallback onDec,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            "$label ($unit)",
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value.toStringAsFixed(0),
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              circleBtn(Icons.remove, onDec),
              const SizedBox(width: 16),
              circleBtn(Icons.add, onInc),
            ],
          ),
        ],
      ),
    );
  }

  Widget circleBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("BMI Tracker"),
        centerTitle: false,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Color(0xFFFFA726),
              child: Icon(Icons.person, color: Colors.black),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Height / Weight selectors
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  statSelector(
                    label: "HEIGHT",
                    value: height,
                    unit: "CM",
                    onInc: () => setState(() => height += 1),
                    onDec: () => setState(() => height -= 1),
                  ),
                  Container(width: 1, height: 100, color: Colors.grey[800]),
                  statSelector(
                    label: "WEIGHT",
                    value: weight,
                    unit: "KG",
                    onInc: () => setState(() => weight += 1),
                    onDec: () => setState(() => weight -= 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Calculate button
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: calculateBMI,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFA726),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.calculate),
                label: const Text(
                  "Calculate & Save Log",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Result card
            if (bmi > 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      "YOUR BMI RESULT",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bmi.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: categoryColor),
                      ),
                      child: Text(
                        category.toUpperCase(),
                        style: TextStyle(
                          color: categoryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        suggestion,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // History section (inline, same page)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                "RECENT HISTORY",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("bmi_records")
                  .orderBy("date", descending: true)
                  .limit(10)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      "Error: ${snapshot.error}",
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text(
                        "No BMI records found",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final dateStr = data['date']?.toString() ?? "";
                    String displayDate = dateStr;
                    try {
                      final dt = DateTime.parse(dateStr);
                      displayDate =
                          "${dt.day} ${_month(dt.month)}, ${dt.year}";
                    } catch (_) {}

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey[850],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.calendar_today,
                                size: 18, color: Colors.grey),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayDate,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  data['category'] ?? "",
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "${_fmtNum(data['weight'])} kg",
                                style: const TextStyle(
                                  color: Color(0xFFFFA726),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "BMI: ${_fmtNum(data['bmi'])}",
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String _fmtNum(dynamic v) {
    if (v == null) return "-";
    final d = (v as num).toDouble();
    return d.toStringAsFixed(1);
  }

  String _month(int m) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[m - 1];
  }
}
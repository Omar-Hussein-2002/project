import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

const Color aouDarkBlue = Color(0xFF002347);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(AOUEvaluationApp());
}

class AOUEvaluationApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AOU Evaluation',
      theme: ThemeData(
        primaryColor: aouDarkBlue,
        scaffoldBackgroundColor: Color(0xFFF9F5F7),
        appBarTheme: AppBarTheme(backgroundColor: aouDarkBlue, centerTitle: true, elevation: 4),
      ),
      home: FirebaseAuth.instance.currentUser != null &&
          FirebaseAuth.instance.currentUser!.emailVerified
          ? HomeScreen()
          : LoginScreen(),
    );
  }
}

// --- حركة سريعة جداً وخاطفة لشاشة الدخول فقط ---
Route _fastRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: Duration(milliseconds: 200), // سرعة عالية جداً
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

Color _getSliderColor(double value) {
  if (value <= 2) return Colors.redAccent;
  if (value <= 3.5) return Colors.orangeAccent;
  return Colors.green;
}

// --- 1. FULL LOGIN SCREEN ---
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _firebaseLogin() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (!email.endsWith("@aou.edu.sa")) {
      _showError("Access Denied: Use @aou.edu.sa email");
      return;
    }

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      if (userCredential.user!.emailVerified) {
        // انتقال سريع جداً
        Navigator.of(context).pushReplacement(_fastRoute(HomeScreen()));
      } else {
        _showError("Verify your email. Check your inbox.");
        await FirebaseAuth.instance.signOut();
      }
    } catch (e) {
      _showError("Login Failed: Incorrect email or password");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Column(children: [
            SizedBox(height: 100),
            Icon(Icons.analytics_outlined, size: 100, color: aouDarkBlue),
            SizedBox(height: 20),
            Text("AOU EVALUATION", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: aouDarkBlue)),
            SizedBox(height: 60),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: "University Email", prefixIcon: Icon(Icons.email), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
            SizedBox(height: 15),
            TextField(controller: _passwordController, decoration: InputDecoration(labelText: "Password", prefixIcon: Icon(Icons.lock), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))), obscureText: true),
            SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: aouDarkBlue, minimumSize: Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: _firebaseLogin,
              child: Text("LOGIN", style: TextStyle(color: Colors.white, fontSize: 18)),
            ),
            SizedBox(height: 30),
            TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => RegisterScreen())), child: Text("Don't have an account? Register")),
          ]),
        ),
      ),
    );
  }
}

// --- 2. FULL REGISTER SCREEN ---
class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  void _registerAndVerify() async {
    String email = _emailController.text.trim();
    if (!email.endsWith("@aou.edu.sa")) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Only @aou.edu.sa emails allowed"), backgroundColor: Colors.red));
      return;
    }
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: _passwordController.text.trim());
      await userCredential.user!.sendEmailVerification();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Verification email sent!"), backgroundColor: Colors.green));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: Padding(
          padding: EdgeInsets.all(30),
          child: Column(children: [
            TextField(controller: _nameController, decoration: InputDecoration(labelText: "Full Name", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
            SizedBox(height: 15),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: "AOU Email", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
            SizedBox(height: 15),
            TextField(controller: _passwordController, decoration: InputDecoration(labelText: "Password", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))), obscureText: true),
            SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: aouDarkBlue, minimumSize: Size(double.infinity, 55)),
              onPressed: _registerAndVerify,
              child: Text("Register & Verify", style: TextStyle(color: Colors.white)),
            ),
          ])),
    );
  }
}

// --- 3. HOME SCREEN ---
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("AOU Evaluation Platform"),
        actions: [
          IconButton(icon: Icon(Icons.logout), onPressed: () async {
            await FirebaseAuth.instance.signOut();
            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (c) => LoginScreen()));
          })
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: Icon(Icons.menu_book), text: "Courses"),
            Tab(icon: Icon(Icons.badge), text: "Staff"),
            Tab(icon: Icon(Icons.location_city), text: "Campus"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDataList("courseReviews"),
          _buildDataList("instructorReviews"),
          _buildDataList("campusReviews"),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: aouDarkBlue,
        icon: Icon(Icons.add, color: Colors.white),
        label: Text("Rate Now", style: TextStyle(color: Colors.white)),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => AddReviewScreen(type: _tabController.index))),
      ),
    );
  }

  Widget _buildDataList(String col) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection(col).orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return Center(child: CircularProgressIndicator());
        var docs = snap.data!.docs;
        if (docs.isEmpty) return Center(child: Text("No records found", style: TextStyle(color: Colors.grey)));

        return ListView.builder(
          padding: EdgeInsets.all(10),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            var d = docs[i];
            double rating = d['rating'].toDouble();
            List<String> currentLabels = [];
            String categoryLabel = "";

            if (col == "courseReviews") {
              currentLabels = ["Content", "Refs", "Balance", "Size", "Benefit"];
            } else if (col == "instructorReviews") {
              currentLabels = ["Comm.", "Support", "Clarity", "Time", "Fairness"];
            } else {
              String cat = d.data().toString().contains('category') ? d['category'] : "";
              categoryLabel = "($cat)";
              if (cat == "Parking") {
                currentLabels = ["Availability", "Security", "Flow", "Lighting", "Surface"];
              } else if (cat == "Professional Certificates") {
                currentLabels = ["Depth", "Market Value", "Fairness", "Expertise", "Support"];
              } else if (cat == "Sports/Court") {
                currentLabels = ["Maint.", "Booking", "Equip.", "Clean.", "Safety"];
              } else {
                currentLabels = ["Org.", "Speaker", "Topic", "Facilities", "Value"];
              }
            }

            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 4,
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: _getSliderColor(rating),
                  child: Text("${rating.toStringAsFixed(1)}", style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
                title: Row(children: [
                  Expanded(child: Text(d['name'], style: TextStyle(fontWeight: FontWeight.bold))),
                  if (categoryLabel.isNotEmpty)
                    Text(categoryLabel, style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.blueGrey)),
                ]),
                subtitle: Text(d['comment'], maxLines: 1, overflow: TextOverflow.ellipsis),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(children: [
                      Divider(),
                      for (int j = 1; j <= 5; j++)
                        _buildCriteriaRow(currentLabels[j-1], d['criteria']['c$j'].toDouble()),
                      SizedBox(height: 10),
                      Align(alignment: Alignment.centerRight, child: Text("Student ID: ${d['studentID']}", style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic))),
                    ]),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCriteriaRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(flex: 3, child: Text(label, style: TextStyle(fontSize: 11))),
        Expanded(flex: 6, child: LinearProgressIndicator(value: value / 5, backgroundColor: Colors.grey[200], color: _getSliderColor(value), minHeight: 6)),
        SizedBox(width: 8),
        Text("${value.toInt()}", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

// --- 4. ADD REVIEW SCREEN ---
class AddReviewScreen extends StatefulWidget {
  final int type;
  AddReviewScreen({required this.type});
  @override
  _AddReviewScreenState createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final _nameController = TextEditingController();
  final _commentController = TextEditingController();
  String _campusCategory = "Professional Certificates";
  Map<String, double> _ratings = {'c1': 3.0, 'c2': 3.0, 'c3': 3.0, 'c4': 3.0, 'c5': 3.0};

  List<String> _getLabels() {
    if (widget.type == 0) return ["Content Coverage", "Reference Quality", "Theory/Practice Balance", "Material Size", "Practical Benefit"];
    if (widget.type == 1) return ["Communication", "Student Support", "Clarity of Explanation", "Punctuality", "Evaluation Fairness"];
    switch (_campusCategory) {
      case "Parking": return ["Availability", "Security", "Exit/Entry Flow", "Lighting", "Surface Quality"];
      case "Professional Certificates": return ["Content Depth", "Market Value", "Exam Fairness", "Instructor Expertise", "Technical Support"];
      case "Sports/Court": return ["Maintenance", "Booking System", "Equipment Quality", "Cleanliness", "Safety"];
      default: return ["Event Organization", "Speaker Quality", "Topic Relevance", "Facilities", "Overall Value"];
    }
  }

  void _save() async {
    if (_nameController.text.isEmpty) return;
    double avg = _ratings.values.reduce((a, b) => a + b) / 5;
    String id = FirebaseAuth.instance.currentUser?.email?.split('@')[0] ?? "User";
    String col = widget.type == 0 ? "courseReviews" : (widget.type == 1 ? "instructorReviews" : "campusReviews");

    await FirebaseFirestore.instance.collection(col).add({
      'name': _nameController.text,
      'category': widget.type == 2 ? _campusCategory : null,
      'rating': avg,
      'criteria': _ratings,
      'comment': _commentController.text,
      'studentID': id,
      'createdAt': FieldValue.serverTimestamp(),
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    var labels = _getLabels();
    return Scaffold(
      appBar: AppBar(title: Text("Submit Evaluation")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(25),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (widget.type == 2) ...[
            DropdownButtonFormField<String>(
              value: _campusCategory,
              items: ["Events", "Professional Certificates", "Parking", "Sports/Court"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() { _campusCategory = v!; }),
              decoration: InputDecoration(labelText: "Category", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
            ),
            SizedBox(height: 20),
          ],
          TextField(controller: _nameController, decoration: InputDecoration(labelText: widget.type == 0 ? "Course Code" : (widget.type == 1 ? "Instructor Name" : "Activity Name"), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
          SizedBox(height: 30),
          for (int i = 0; i < 5; i++) ...[
            Text(labels[i], style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Slider(
              value: _ratings['c${i + 1}']!,
              min: 1, max: 5, divisions: 4,
              activeColor: _getSliderColor(_ratings['c${i + 1}']!),
              label: _ratings['c${i + 1}']!.toInt().toString(),
              onChanged: (v) => setState(() => _ratings['c${i + 1}'] = v),
            ),
          ],
          TextField(controller: _commentController, decoration: InputDecoration(labelText: "Comment", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))), maxLines: 2),
          SizedBox(height: 30),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: aouDarkBlue, minimumSize: Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            onPressed: _save,
            child: Text("SUBMIT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          )
        ]),
      ),
    );
  }
}
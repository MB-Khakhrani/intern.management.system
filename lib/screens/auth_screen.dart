import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intern_management_system/screens/admin_dashboard.dart';
import 'package:intern_management_system/screens/intern_dashboard.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final loginFormKey = GlobalKey<FormState>();
  final signupFormKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final signupEmailController = TextEditingController();
  final signupPasswordController = TextEditingController();

  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  bool isLoading = false;

  String selectedDepartment = 'Unassigned';
  final List<String> departments = [
    'Development',
    'Design',
    'Marketing',
    'HR',
    'Unassigned',
  ];

  @override
  void dispose() {
    nameController.dispose();
    signupEmailController.dispose();
    signupPasswordController.dispose();

    loginEmailController.dispose();
    loginPasswordController.dispose();

    super.dispose();
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: loginEmailController.text.trim(),
            password: loginPasswordController.text.trim(),
          );
      await userBasedRole(userCredential.user!.uid);
    } on FirebaseAuthException catch (e) {
      showError(e.message ?? 'Login failed');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> signUp() async {
    if (!signupFormKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: signupEmailController.text.trim(),
            password: signupPasswordController.text.trim(),
          );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
            'uid': userCredential.user!.uid,
            'name': nameController.text.trim(),
            'email': signupEmailController.text.trim(),
            'role': 'intern',
            'department': selectedDepartment,
            'joinDate': FieldValue.serverTimestamp(),
          });
      await userBasedRole(userCredential.user!.uid);
    } on FirebaseAuthException catch (e) {
      showError(e.message ?? 'Sign up failed');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
    return;
  }

  Future<void> userBasedRole(String uid) async {
    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (!mounted) return;

      if (userDoc.exists) {
        String role = userDoc.get('role');

        if (role == 'admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => AdminDashboard()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => InternDashboard()),
          );
        }
      }
    } catch (e) {
      print('Firebase error $e');
      showError('Database erro.');
    }
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: FocusManager.instance.primaryFocus?.unfocus,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            bottom: TabBar(
              indicatorColor: Colors.grey,
              indicatorSize: TabBarIndicatorSize.tab,

              tabs: [
                Tab(
                  child: Text(
                    'LOGIN',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
                Tab(
                  child: Text(
                    'SIGN-UP',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
              ],
            ),
          ),
          body: TabBarView(children: [_login(), _signup()]),
        ),
      ),
    );
  }

  Widget _login() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Form(
        key: loginFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Email:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            TextFormField(
              controller: loginEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'e.g., abc@gmail.com',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              validator: (value) => value!.isEmpty || !value.contains('@')
                  ? 'Enter a valid email'
                  : null,
            ),
            SizedBox(height: 16),
            Text(
              'Password:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            TextFormField(
              controller: loginPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              validator: (value) => value!.isEmpty || value.length < 6
                  ? 'Password must be atleast 6 characters'
                  : null,
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1B233D),
                ),
                child: isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'Login',
                        style: TextStyle(color: Colors.white, fontSize: 24),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _signup() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Form(
        key: signupFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Name:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            TextFormField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: 'e.g., John Doe',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              validator: (value) => value!.isEmpty ? 'Enter your name' : null,
            ),
            SizedBox(height: 16),
            Text(
              'Email:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            TextFormField(
              controller: signupEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'e.g., abc@gmail.com',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              validator: (value) => value!.isEmpty || !value.contains('@')
                  ? 'Enter a valid email'
                  : null,
            ),
            SizedBox(height: 16),
            Text(
              'Password:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            TextFormField(
              controller: signupPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              validator: (value) => value!.isEmpty || value.length < 6
                  ? 'Password must be atleast 6 characters'
                  : null,
            ),
            SizedBox(height: 16),
            Text(
              'Department:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedDepartment,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              items: departments.map((dept) {
                return DropdownMenuItem(value: dept, child: Text(dept));
              }).toList(),
              onChanged: (val) {
                setState(() {
                  selectedDepartment = val!;
                });
              },
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : signUp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1B233D),
                ),
                child: isLoading
                    ? CircularProgressIndicator()
                    : Text(
                        'Sign Up',
                        style: TextStyle(color: Colors.white, fontSize: 24),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

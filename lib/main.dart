import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthScreen(),
    );
  }
}

/// Main Authentication Screen — shows Register or Login forms
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool showLogin = true; // Toggle between login & register

  void toggleView() {
    setState(() => showLogin = !showLogin);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Firebase Auth Demo")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: showLogin
              ? LoginForm(auth: _auth, toggleView: toggleView)
              : RegisterForm(auth: _auth, toggleView: toggleView),
        ),
      ),
    );
  }
}

/// Registration Form
class RegisterForm extends StatefulWidget {
  final FirebaseAuth auth;
  final VoidCallback toggleView;
  const RegisterForm({required this.auth, required this.toggleView, super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _message = "";

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await widget.auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      setState(() => _message = "✅ Registered successfully!");
    } on FirebaseAuthException catch (e) {
      setState(() => _message = e.message ?? "Registration failed");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text("Register", style: TextStyle(fontSize: 22)),
        const SizedBox(height: 10),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) => value == null || !value.contains('@')
                    ? 'Enter a valid email'
                    : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) => value == null || value.length < 6
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: _register,
                child: const Text("Register"),
              ),
              TextButton(
                onPressed: widget.toggleView,
                child: const Text("Already have an account? Sign in"),
              ),
              const SizedBox(height: 10),
              Text(_message, style: const TextStyle(color: Colors.green)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Login Form
class LoginForm extends StatefulWidget {
  final FirebaseAuth auth;
  final VoidCallback toggleView;
  const LoginForm({required this.auth, required this.toggleView, super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _message = "";

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await widget.auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ProfileScreen()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _message = e.message ?? "Login failed");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text("Sign In", style: TextStyle(fontSize: 22)),
        const SizedBox(height: 10),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) => value == null || !value.contains('@')
                    ? 'Enter a valid email'
                    : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) => value == null || value.isEmpty
                    ? 'Enter your password'
                    : null,
              ),
              const SizedBox(height: 15),
              ElevatedButton(onPressed: _login, child: const Text("Login")),
              TextButton(
                onPressed: widget.toggleView,
                child: const Text("Don’t have an account? Register"),
              ),
              const SizedBox(height: 10),
              Text(_message, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Profile Screen — shows email, change password, logout
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _passwordController = TextEditingController();
  String _message = "";

  Future<void> _changePassword() async {
    try {
      await _auth.currentUser?.updatePassword(_passwordController.text.trim());
      setState(() => _message = "✅ Password updated successfully!");
    } on FirebaseAuthException catch (e) {
      setState(() => _message = e.message ?? "Password update failed");
    }
  }

  Future<void> _signOut() async {
    await _auth.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Signed in as: ${user?.email ?? 'No user'}",
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 30),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: "New Password",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _changePassword,
              child: const Text("Change Password"),
            ),
            const SizedBox(height: 10),
            Text(_message, style: const TextStyle(color: Colors.green)),
          ],
        ),
      ),
    );
  }
}

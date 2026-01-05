import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'information.dart';

/// --- Simple EmailInput (controller use pannirukken) ---
class EmailInput extends StatelessWidget {
  final TextEditingController controller;
  const EmailInput({super.key, required this.controller});
  
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(
        labelText: 'Email',
        border: OutlineInputBorder(),
      ),
    );
  }
}

/// --- SignUp Page: create user and send verification link ---
class MailVerify extends StatefulWidget {
  const MailVerify({super.key});

  @override
  State<MailVerify> createState() => _MailVerifyState();
}

class _MailVerifyState extends State<MailVerify> {
  final emailController = TextEditingController();
  final passController = TextEditingController();
  bool loading = false;

  Future<void> signUpAndSendVerification() async {
    setState(() => loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passController.text.trim(),
      );
      await cred.user?.sendEmailVerification();
      // Push to verify page
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const VerifyPage()),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification mail sent. Check your inbox.')),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message ?? 'Auth error')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Up'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            EmailInput(controller: emailController),
            const SizedBox(height: 12),
            TextField(
              controller: passController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: signUpAndSendVerification,
                    child: const Text('Sign up & Send verification'),
                  ),
            const SizedBox(height: 12),
            const Text(
              'After you click the link in your email, come to Verify page and press "I verified — check now".',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// --- VerifyPage: reload user and check emailVerified, then go to InfoPage (creates file) ---
class VerifyPage extends StatefulWidget {
  const VerifyPage({super.key});
  
  @override
  State<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends State<VerifyPage> {
  final _auth = FirebaseAuth.instance;
  bool loading = false;
  bool canResend = true;
  Timer? _timer;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    // Auto poll every 5s to see if user verified via email link
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _autoCheckVerified());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> checkVerified() async {
    setState(() => loading = true);
    try {
      final user = _auth.currentUser;
      if (user == null) {
        // no user -> back to signup
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MailVerify()));
        return;
      }
      await user.reload(); // important
      final updated = _auth.currentUser;
      if (updated != null && updated.emailVerified) {
        // create info file then navigate to InfoPage
        await _createInfoFile(updated.email ?? 'unknown');
        if (!mounted) return;
        _timer?.cancel();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CreateProfilePage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Not verified yet. Open email and click link.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  // Silent background checker used by the periodic timer
  Future<void> _autoCheckVerified() async {
    if (_checking) return;
    _checking = true;
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      await user.reload();
      final updated = _auth.currentUser;
      if (updated != null && updated.emailVerified) {
        await _createInfoFile(updated.email ?? 'unknown');
        if (!mounted) return;
        _timer?.cancel();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CreateProfilePage()),
        );
      }
    } catch (_) {
      // ignore background errors
    } finally {
      _checking = false;
    }
  }

  Future<void> resendVerification() async {
    setState(() => loading = true);
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'No signed-in user';
      if (!canResend) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please wait before resending')));
        return;
      }
      await user.sendEmailVerification();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Verification email resent')));
      setState(() => canResend = false);
      Future.delayed(const Duration(seconds: 30), () {
        if (mounted) setState(() => canResend = true);
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(builder: (_) => const MailVerify()));
  }

  // create a simple text file with email and UTC timestamp
  Future<void> _createInfoFile(String email) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/user_info.txt');
      final now = DateTime.now().toUtc().toIso8601String();
      final content = 'email: $email\nverified_at_utc: $now\n';
      await file.writeAsString(content);
    } catch (e) {
      debugPrint('Failed to write file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = _auth.currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Email')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Verification mail sent to:'),
            const SizedBox(height: 8),
            Text(email, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: checkVerified, child: const Text('I verified — check now')),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: canResend ? resendVerification : null,
                child: const Text('Resend verification')),
            const SizedBox(height: 12),
            TextButton(onPressed: signOut, child: const Text('Sign out')),
          ],
        ),
      ),
    );
  }
}

/// --- InfoPage: reads saved file and shows info ---
class InfoPage extends StatefulWidget {
  const InfoPage({super.key});
  
  @override
  State<InfoPage> createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage> {
  String fileContent = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _readInfoFile();
  }

  Future<void> _readInfoFile() async {
    setState(() => loading = true);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/user_info.txt');
      if (await file.exists()) {
        final text = await file.readAsString();
        setState(() => fileContent = text);
      } else {
        final user = FirebaseAuth.instance.currentUser;
        setState(() => fileContent =
            'No saved file found.\nEmail: ${user?.email ?? "unknown"}\nVerified: ${user?.emailVerified ?? false}');
      }
    } catch (e) {
      setState(() => fileContent = 'Error reading file: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _signOutAndBack() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(builder: (_) => const MailVerify()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Info'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _readInfoFile,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOutAndBack,
          ),
        ],
      ),
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(fileContent, style: const TextStyle(fontSize: 16)),
              ),
      ),
    );
  }
}

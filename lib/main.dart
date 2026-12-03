import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const YinMyoNyeinApp());
}

const plum = Color(0xFF784477);
const pink = Color(0xFFD875A7);

class YinMyoNyeinApp extends StatelessWidget {
  const YinMyoNyeinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ယဉ်မျိုးငြိမ်း',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: plum),
        scaffoldBackgroundColor: const Color(0xFFFFF7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: plum,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data == null ? const SignInPage() : const HomePage();
      },
    );
  }
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final phone = TextEditingController();
  final otp = TextEditingController();
  String mode = 'email';
  String? verificationId;
  bool busy = false;

  Future<void> message(String text) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> emailRegister() async {
    if (name.text.trim().isEmpty || email.text.trim().isEmpty ||
        password.text.length < 8) {
      await message('အမည်၊ အီးမေးလ်နှင့် အနည်းဆုံး ၈ လုံးရှိသော စကားဝှက် ဖြည့်ပါ။');
      return;
    }
    setState(() => busy = true);
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );
      await credential.user!.updateDisplayName(name.text.trim());
      await credential.user!.sendEmailVerification();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .set({
        'name': name.text.trim(),
        'email': email.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      await message('အကောင့်ဖွင့်ပြီးပါပြီ။ အီးမေးလ်ထဲက အတည်ပြုလင့်ခ်ကို နှိပ်ပါ။');
    } on FirebaseAuthException catch (e) {
      await message(e.message ?? 'အကောင့်ဖွင့်ရာတွင် အမှားရှိနေပါသည်။');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> emailLogin() async {
    setState(() => busy = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );
    } on FirebaseAuthException catch (e) {
      await message(e.message ?? 'ဝင်ရောက်၍ မရပါ။');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> sendPhoneCode() async {
    if (phone.text.trim().isEmpty) {
      await message('နိုင်ငံကုဒ်ပါသော ဖုန်းနံပါတ်ထည့်ပါ။ ဥပမာ +959...');
      return;
    }
    setState(() => busy = true);
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phone.text.trim(),
      verificationCompleted: (credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
      },
      verificationFailed: (e) => message(e.message ?? 'OTP ပို့မရပါ။'),
      codeSent: (id, _) async {
        if (mounted) {
          setState(() {
            verificationId = id;
            busy = false;
          });
        }
        await message('OTP ကုဒ် ပို့ပြီးပါပြီ။');
      },
      codeAutoRetrievalTimeout: (id) {
        verificationId = id;
      },
    );
    if (mounted) setState(() => busy = false);
  }

  Future<void> verifyPhoneCode() async {
    if (verificationId == null || otp.text.trim().isEmpty) {
      await message('OTP ကုဒ်ကို ဖြည့်ပါ။');
      return;
    }
    setState(() => busy = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId!,
        smsCode: otp.text.trim(),
      );
      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);
      await FirebaseFirestore.instance
          .collection('users')
          .doc(result.user!.uid)
          .set({
        'name': name.text.trim().isEmpty ? 'အသုံးပြုသူ' : name.text.trim(),
        'phone': result.user!.phoneNumber,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseAuthException catch (e) {
      await message(e.message ?? 'OTP အတည်ပြု၍ မရပါ။');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    name.dispose(); email.dispose(); password.dispose();
    phone.dispose(); otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Icon(Icons.favorite, color: pink, size: 54),
                const SizedBox(height: 8),
                const Text('ယဉ်မျိုးငြိမ်း',
                    style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold,
                        color: plum)),
                const Text('အချစ်တွေမျှဝေမယ်၊ အလွမ်းတွေ ရင်ဖွင့်မယ်'),
                const SizedBox(height: 25),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'email', label: Text('အီးမေးလ်')),
                    ButtonSegment(value: 'phone', label: Text('ဖုန်းနံပါတ်')),
                  ],
                  selected: {mode},
                  onSelectionChanged: (v) => setState(() => mode = v.first),
                ),
                const SizedBox(height: 18),
                TextField(controller: name,
                    decoration: const InputDecoration(labelText: 'အသုံးပြုသူအမည်')),
                const SizedBox(height: 12),
                if (mode == 'email') ...[
                  TextField(controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'အီးမေးလ်')),
                  const SizedBox(height: 12),
                  TextField(controller: password, obscureText: true,
                      decoration: const InputDecoration(labelText: 'စကားဝှက် (အနည်းဆုံး ၈ လုံး)')),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: plum,
                        minimumSize: const Size.fromHeight(48)),
                    onPressed: busy ? null : emailRegister,
                    child: Text(busy ? 'ခဏစောင့်ပါ...' : 'အကောင့်အသစ်ဖွင့်မယ်'),
                  ),
                  TextButton(onPressed: busy ? null : emailLogin,
                      child: const Text('အကောင့်ရှိပြီးသားလား။ ဝင်ရောက်မယ်')),
                ] else ...[
                  TextField(controller: phone, keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'ဖုန်းနံပါတ်',
                        hintText: '+959xxxxxxxxx',
                      )),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: plum,
                        minimumSize: const Size.fromHeight(48)),
                    onPressed: busy ? null : sendPhoneCode,
                    child: const Text('OTP ကုဒ် ပို့မယ်'),
                  ),
                  if (verificationId != null) ...[
                    const SizedBox(height: 12),
                    TextField(controller: otp, keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'SMS မှရရှိသော OTP ကုဒ်')),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: pink,
                          minimumSize: const Size.fromHeight(48)),
                      onPressed: busy ? null : verifyPhoneCode,
                      child: const Text('အတည်ပြုမယ်'),
                    ),
                  ],
                ],
                const SizedBox(height: 12),
                const Text('အကောင့်အစစ်အတွက် Firebase ချိတ်ဆက်မှု လိုအပ်ပါသည်။',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final post = TextEditingController();
  String category = 'အလွမ်းစာသား';

  Future<void> publish() async {
    final user = FirebaseAuth.instance.currentUser!;
    if (post.text.trim().isEmpty) return;
    await FirebaseFirestore.instance.collection('posts').add({
      'text': post.text.trim(),
      'category': category,
      'uid': user.uid,
      'displayName': user.displayName ?? 'အသုံးပြုသူ',
      'createdAt': FieldValue.serverTimestamp(),
      'likes': <String>[],
    });
    post.clear();
    if (mounted) FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    post.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ယဉ်မျိုးငြိမ်း 🌸'),
        actions: [
          IconButton(
            tooltip: 'ထွက်မယ်',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              TextField(controller: post, maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'ရင်ထဲက အချစ်၊ အလွမ်းစာသားလေး ရေးပါ...',
                )),
              const SizedBox(height: 8),
              Row(children: [
                DropdownButton<String>(
                  value: category,
                  items: ['အချစ်စာသား','အလွမ်းစာသား','ကဗျာ']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                  onChanged: (v) => setState(() => category = v!),
                ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: plum),
                  onPressed: publish,
                  child: const Text('မျှဝေမယ်'),
                )
              ])
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('posts')
                  .orderBy('createdAt', descending: true).limit(50).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('စာသားများ ဖတ်ရှုရာတွင် အမှားရှိနေပါသည်။'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('ပထမဆုံး အချစ်စာသားလေး မျှဝေလိုက်ပါ။'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data = doc.data();
                    final likes = List<String>.from(data['likes'] ?? []);
                    final liked = likes.contains(user.uid);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('🌷 ${data['displayName'] ?? 'အသုံးပြုသူ'}',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(data['category'] ?? '',
                                style: const TextStyle(fontSize: 11, color: pink)),
                            const SizedBox(height: 10),
                            Text(data['text'] ?? ''),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () => doc.reference.update({
                                'likes': liked
                                    ? FieldValue.arrayRemove([user.uid])
                                    : FieldValue.arrayUnion([user.uid])
                              }),
                              icon: Icon(liked ? Icons.favorite : Icons.favorite_border,
                                  color: pink),
                              label: Text('သဘောကျ ${likes.length}'),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

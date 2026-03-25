import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'Forgot_password_page.dart';
import 'Register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false, _showPwd = false;
  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _anim.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailCtrl.text.trim(), password: _passwordCtrl.text.trim());
    } on FirebaseAuthException catch (e) {
      String msg = 'Erreur de connexion';
      if (e.code == 'user-not-found') msg = 'Aucun compte pour cet email';
      if (e.code == 'wrong-password') msg = 'Mot de passe incorrect';
      if (e.code == 'invalid-email') msg = 'Email invalide';
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(msg))
          ]),
          backgroundColor: const Color(0xFFE50914),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: Stack(children: [
        Positioned(
            top: -80,
            right: -80,
            child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      const Color(0xFFE50914).withOpacity(0.15),
                      Colors.transparent
                    ])))),
        Positioned(
            bottom: -60,
            left: -60,
            child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      const Color(0xFFE50914).withOpacity(0.08),
                      Colors.transparent
                    ])))),
        SafeArea(
            child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                  position: _slide,
                  child: Form(
                      key: _formKey,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 60),
                            Center(
                                child: Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                        color: const Color(0xFFE50914),
                                        borderRadius: BorderRadius.circular(22),
                                        boxShadow: [
                                          BoxShadow(
                                              color: const Color(0xFFE50914)
                                                  .withOpacity(0.5),
                                              blurRadius: 30,
                                              spreadRadius: 2)
                                        ]),
                                    child: const Icon(Icons.play_arrow_rounded,
                                        color: Colors.white, size: 46))),
                            const SizedBox(height: 28),
                            const Center(
                                child: Text('VideoApp',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.5))),
                            const SizedBox(height: 6),
                            Center(
                                child: Text(
                                    'Connectez-vous pour accéder aux vidéos',
                                    style: TextStyle(
                                        color: Colors.white.withOpacity(0.45),
                                        fontSize: 13))),
                            const SizedBox(height: 50),
                            const Text('Adresse email',
                                style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5)),
                            const SizedBox(height: 8),
                            TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 15),
                                validator: (v) {
                                  if (v == null || v.isEmpty)
                                    return 'Email requis';
                                  if (!v.contains('@')) return 'Email invalide';
                                  return null;
                                },
                                decoration: _inputDeco(
                                    'votre@email.com', Icons.email_outlined)),
                            const SizedBox(height: 20),
                            const Text('Mot de passe',
                                style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5)),
                            const SizedBox(height: 8),
                            TextFormField(
                                controller: _passwordCtrl,
                                obscureText: !_showPwd,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 15),
                                validator: (v) {
                                  if (v == null || v.isEmpty)
                                    return 'Mot de passe requis';
                                  if (v.length < 6)
                                    return 'Minimum 6 caractères';
                                  return null;
                                },
                                decoration: _inputDeco(
                                    '••••••••', Icons.lock_outline_rounded,
                                    isPwd: true)),
                            Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                    onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const ForgotPasswordPage())),
                                    child: const Text('Mot de passe oublié ?',
                                        style: TextStyle(
                                            color: Color(0xFFE50914),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600)))),
                            const SizedBox(height: 10),
                            SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                    onPressed: _loading ? null : _login,
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFE50914),
                                        foregroundColor: Colors.white,
                                        disabledBackgroundColor:
                                            const Color(0xFFE50914)
                                                .withOpacity(0.5),
                                        elevation: 8,
                                        shadowColor: const Color(0xFFE50914)
                                            .withOpacity(0.5),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16))),
                                    child: _loading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.5))
                                        : const Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                                Text('Se connecter',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        letterSpacing: 0.5)),
                                                SizedBox(width: 8),
                                                Icon(
                                                    Icons.arrow_forward_rounded,
                                                    size: 20)
                                              ]))),
                            const SizedBox(height: 32),
                            Row(children: [
                              Expanded(
                                  child: Divider(
                                      color: Colors.white.withOpacity(0.1))),
                              Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Text('ou',
                                      style: TextStyle(
                                          color: Colors.white.withOpacity(0.3),
                                          fontSize: 13))),
                              Expanded(
                                  child: Divider(
                                      color: Colors.white.withOpacity(0.1)))
                            ]),
                            const SizedBox(height: 24),
                            Center(
                                child: GestureDetector(
                                    onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const RegisterPage())),
                                    child: RichText(
                                        text: TextSpan(
                                            text: "Pas encore de compte ? ",
                                            style: TextStyle(
                                                color: Colors.white
                                                    .withOpacity(0.45),
                                                fontSize: 14),
                                            children: const [
                                          TextSpan(
                                              text: "S'inscrire",
                                              style: TextStyle(
                                                  color: Color(0xFFE50914),
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14))
                                        ])))),
                            const SizedBox(height: 40),
                          ])))),
        )),
      ]),
    );
  }

  InputDecoration _inputDeco(String hint, IconData icon, {bool isPwd = false}) {
    return InputDecoration(
        hintText: hint,
        hintStyle:
            TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20),
        suffixIcon: isPwd
            ? IconButton(
                icon: Icon(
                    _showPwd
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white38,
                    size: 20),
                onPressed: () => setState(() => _showPwd = !_showPwd))
            : null,
        filled: true,
        fillColor: const Color(0xFF141420),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE50914), width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5)),
        errorStyle: const TextStyle(color: Colors.redAccent),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16));
  }
}

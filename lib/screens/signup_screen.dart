import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:traveling_app/providers/auth_provider.dart';
import 'package:confetti/confetti.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  double _scale = 1.0;

  late AnimationController _formAnimController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  late AnimationController _lottiePulseController;
  late AnimationController _bgGradientController;
  late AnimationController _textTypingController;

  late ConfettiController _confettiController;

  String _typedText = "";
  final String _fullText = "🌍 Welcome to Traveling App!\nLet's Signup";

  @override
  void initState() {
    super.initState();

    // 🔹 Form Animation
    _formAnimController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnim = CurvedAnimation(parent: _formAnimController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _formAnimController, curve: Curves.easeOut));
    _formAnimController.forward();

    // 🔹 Lottie pulse animation
    _lottiePulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
      lowerBound: 0.95,
      upperBound: 1.05,
    )..repeat(reverse: true);

    // 🔹 Gradient background
    _bgGradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    // 🔹 Confetti
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));

    // 🔹 Typewriter Effect
    _textTypingController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _fullText.length * 80),
    )..addListener(() {
        if (!mounted) return;
        setState(() {
          int count = (_fullText.length * _textTypingController.value).round();
          _typedText = _fullText.substring(0, count);
        });
      });
    _textTypingController.forward();
  }

  @override
  void dispose() {
    _formAnimController.dispose();
    _lottiePulseController.dispose();
    _bgGradientController.dispose();
    _textTypingController.dispose();
    _confettiController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await Future.delayed(const Duration(seconds: 1)); // mimic API call

      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      if (password != "123456") {
        if (!mounted) return;
        setState(() => _isLoading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("❌ Wrong password, try again!"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      String username = email.contains("@") ? email.split("@")[0] : email;

      if (!mounted) return;
      Provider.of<AuthProvider>(context, listen: false).login(email, password);

      // 🎉 Confetti blast
      _confettiController.play();

      // 🎉 Success modal with Lottie
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => Center(
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset("assets/success.json", height: 150, repeat: false),
                const SizedBox(height: 10),
                Text(
                  "Welcome, $username 🎉",
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      );

      // 🔹 Navigate to TabsScreen
      Future.delayed(const Duration(seconds: 3), () {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed('/');
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.indigo, width: 2),
        borderRadius: BorderRadius.circular(15),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgGradientController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.indigo,
                  Colors.purple,
                  Colors.deepOrange.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [
                  0.2 + 0.2 * _bgGradientController.value,
                  0.5,
                  0.8 - 0.2 * _bgGradientController.value
                ],
              ),
            ),
            child: child,
          );
        },
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 🎉 Confetti
              ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                emissionFrequency: 0.08,
                numberOfParticles: 20,
                colors: [Colors.red, Colors.blue, Colors.green, Colors.orange],
              ),

              // 🌍 Rotating Globe Lottie Background
              Positioned(
                top: 100,
                child: Opacity(
                  opacity: 0.15,
                  child: Lottie.asset(
                    'assets/globe.json',
                    height: 250,
                    repeat: true,
                  ),
                ),
              ),

              // Signup Form
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 12,
                      shadowColor: Colors.black54,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 🔹 Pulsing Travel Animation
                              ScaleTransition(
                                scale: _lottiePulseController,
                                child: Lottie.asset(
                                  'assets/travel.json',
                                  height: 160,
                                  repeat: true,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // 🔹 Typewriter Welcome Text
                              ShaderMask(
                                shaderCallback: (bounds) {
                                  return const LinearGradient(
                                    colors: [Colors.blue, Colors.purple, Colors.pink],
                                    tileMode: TileMode.mirror,
                                  ).createShader(bounds);
                                },
                                child: Text(
                                  _typedText,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _emailController,
                                decoration: _inputDecoration("Email", Icons.email),
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) =>
                                    value!.isEmpty ? "Enter any email" : null,
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                controller: _passwordController,
                                decoration:
                                    _inputDecoration("Password", Icons.lock),
                                obscureText: true,
                                validator: (value) =>
                                    value!.isEmpty ? "Enter password" : null,
                              ),
                              const SizedBox(height: 25),

                              // 🔹 Playful Signup Button
                              _isLoading
                                  ? Lottie.asset(
                                      "assets/checkbox.json",
                                      width: 100,
                                      height: 100,
                                      repeat: true,
                                    )
                                  : GestureDetector(
                                      onTapDown: (_) {
                                        setState(() => _scale = 0.9);
                                      },
                                      onTapUp: (_) {
                                        setState(() => _scale = 1.0);
                                      },
                                      onTapCancel: () {
                                        setState(() => _scale = 1.0);
                                      },
                                      onTap: _submit,
                                      child: AnimatedScale(
                                        scale: _scale,
                                        duration:
                                            const Duration(milliseconds: 200),
                                        curve: Curves.elasticOut,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 40, vertical: 14),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Colors.deepPurple,
                                                Colors.indigo,
                                                Colors.blueAccent
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(30),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black26,
                                                blurRadius: 8,
                                                offset: Offset(0, 4),
                                              ),
                                              BoxShadow(
                                                color: Colors.pinkAccent
                                                    .withOpacity(0.4),
                                                blurRadius: 16,
                                                spreadRadius: 1,
                                              )
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: const [
                                              Icon(Icons.flight_takeoff,
                                                  color: Colors.white),
                                              SizedBox(width: 10),
                                              Text(
                                                "Signup",
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

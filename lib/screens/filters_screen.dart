import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:confetti/confetti.dart';
import '../widgets/app_drawer.dart';

class FiltersScreen extends StatefulWidget {
  static const screenRoute = '/filters';

  final Function saveFilters;
  final Map<String, bool> currentFilters;

  const FiltersScreen(this.currentFilters, this.saveFilters, {Key? key})
      : super(key: key);

  @override
  _FiltersScreenState createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen>
    with TickerProviderStateMixin {
  var _summer = false;
  var _winter = false;
  var _family = false;

  late AnimationController _headerController;
  late Animation<double> _scaleAnimation;
  late ConfettiController _confettiController;
  late AnimationController _saveBtnController;
  late AnimationController _bgController;
  late AnimationController _resetBtnController;

  @override
  void initState() {
    _summer = widget.currentFilters['summer'] ?? false;
    _winter = widget.currentFilters['winter'] ?? false;
    _family = widget.currentFilters['family'] ?? false;

    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeInOut),
    );

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    _saveBtnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..repeat(reverse: true);

    _resetBtnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    super.initState();
  }

  @override
  void dispose() {
    _headerController.dispose();
    _confettiController.dispose();
    _saveBtnController.dispose();
    _bgController.dispose();
    _resetBtnController.dispose();
    super.dispose();
  }

  Widget buildSwitchCard(
      String title, String subtitle, bool currentValue, Function(bool) updateValue,
      {Color? activeColor, String? icon}) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => updateValue(!currentValue));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: currentValue
                ? [activeColor ?? Colors.indigo, Colors.black.withOpacity(0.7)]
                : [Colors.grey.shade300, Colors.grey.shade200],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            if (currentValue)
              BoxShadow(
                color: activeColor?.withOpacity(0.6) ?? Colors.indigoAccent,
                blurRadius: 25,
                spreadRadius: 3,
              ),
          ],
        ),
        child: ListTile(
          leading: icon != null
              ? Lottie.asset(icon, width: 50, height: 50, repeat: currentValue)
              : null,
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: currentValue ? Colors.white : Colors.black87,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              color: currentValue ? Colors.white70 : Colors.black54,
            ),
          ),
          trailing: Switch(
            value: currentValue,
            onChanged: (newValue) {
              HapticFeedback.lightImpact();
              setState(() => updateValue(newValue));
            },
            activeColor: activeColor ?? Colors.indigo,
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return AnimatedBuilder(
      animation: _saveBtnController,
      builder: (context, child) {
        return GestureDetector(
          onTap: () {
            final selectedFilters = {
              'summer': _summer,
              'winter': _winter,
              'family': _family,
            };
            widget.saveFilters(selectedFilters);

            HapticFeedback.heavyImpact();
            _saveBtnController.forward(from: 0);
            _confettiController.play();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Filters saved! 🎉', textAlign: TextAlign.center),
                backgroundColor: Colors.deepPurple,
                duration: Duration(seconds: 2),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.deepPurple, Colors.purpleAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                )
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: Tween(begin: 1.0, end: 1.3).animate(
                      CurvedAnimation(
                          parent: _saveBtnController, curve: Curves.easeOut)),
                  child: const Icon(Icons.check, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 8),
                const Text(
                  "Save Filters",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildResetButton() {
    return AnimatedBuilder(
      animation: _resetBtnController,
      builder: (context, child) {
        return GestureDetector(
          onTap: () {
            HapticFeedback.mediumImpact();
            setState(() {
              _summer = false;
              _winter = false;
              _family = false;
            });
            _resetBtnController.forward(from: 0);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Filters reset! 🔄', textAlign: TextAlign.center),
                backgroundColor: Colors.redAccent,
                duration: Duration(seconds: 2),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.redAccent,
              borderRadius: BorderRadius.circular(25),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.refresh, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  "Reset All",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Filters",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              Shadow(
                blurRadius: 6,
                color: Colors.black54,
                offset: Offset(1, 2),
              ),
            ],
          ),
        ),
        flexibleSpace: AnimatedBuilder(
          animation: _bgController,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.indigo,
                    Colors.purple,
                    Colors.deepPurpleAccent
                        .withOpacity(0.6 + 0.4 * _bgController.value),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            );
          },
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff6a11cb), Color(0xff2575fc)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              Hero(
                tag: "headerTrip",
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    height: 160,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage('assets/travell.jpg'),
                        fit: BoxFit.cover,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.4),
                            Colors.transparent
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          "Choose Your Trip",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                  color: Colors.black54,
                                  blurRadius: 4,
                                  offset: Offset(2, 2)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: ListView(
                  children: [
                    buildSwitchCard(
                      'Summer Trips Only',
                      'Show trips available in summer',
                      _summer,
                      (newValue) => _summer = newValue,
                      activeColor: Colors.orangeAccent,
                      icon: 'assets/sun.json',
                    ),
                    buildSwitchCard(
                      'Winter Trips Only',
                      'Show trips available in winter',
                      _winter,
                      (newValue) => _winter = newValue,
                      activeColor: Colors.cyanAccent,
                      icon: 'assets/snow.json',
                    ),
                    buildSwitchCard(
                      'Family Trips Only',
                      'Show trips suitable for families',
                      _family,
                      (newValue) => _family = newValue,
                      activeColor: Colors.greenAccent,
                      icon: 'assets/family.json',
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildResetButton(),
                  _buildSaveButton(),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerTop,
      floatingActionButton: ConfettiWidget(
        confettiController: _confettiController,
        blastDirectionality: BlastDirectionality.explosive,
        shouldLoop: false,
        colors: [Colors.orange, Colors.pink, Colors.green, Colors.blue],
        createParticlePath: (size) {
          final path = Path();
          path.addOval(Rect.fromCircle(center: Offset.zero, radius: 6));
          return path;
        },
      ),
    );
  }
}
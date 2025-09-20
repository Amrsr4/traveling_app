import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:traveling_app/screens/categories_screen.dart';
import 'package:traveling_app/screens/favorites_screen.dart';
import 'package:traveling_app/widgets/app_drawer.dart';
import 'package:confetti/confetti.dart';
import 'package:traveling_app/models/trip.dart';
import 'dart:math' as math;
import 'dart:async';

class TabsScreen extends StatefulWidget {
  final List<Trip> favoriteTrips;
  final Function(String) removeFavorite;

  const TabsScreen({
    super.key,
    required this.favoriteTrips,
    required this.removeFavorite,
  });

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> with TickerProviderStateMixin {
  int _selectedIndex = -1;
  
  // Animation Controllers
  late AnimationController _bgController;
  late AnimationController _pulseController;
  late AnimationController _floatingController;
  late AnimationController _slideController;
  late AnimationController _rotateController;
  late AnimationController _particleController;
  late AnimationController _breathingController;
  late AnimationController _waveController;
  late AnimationController _starController;
  late AnimationController _glowController;
  late AnimationController _morphController;
  late AnimationController _rippleController;
  late ConfettiController _confettiController;
  
  // Timers and Data
  late Timer _timeUpdateTimer;
  late Timer _weatherTimer;
  late Timer _motivationTimer;
  String _currentTime = '';
  String _currentDate = '';
  int _stepCount = 0;
  double _batteryLevel = 0.85;
  bool _isNightMode = false;
  bool _showParticles = true;
  bool _showWaves = true;
  bool _showStars = true;
  String _weatherEmoji = '☀️';
  String _temperature = '24°C';
  String _motivationalQuote = 'Adventure awaits!';
  int _quoteIndex = 0;
  
  // Enhanced visual elements
  List<Particle> _particles = [];
  List<FloatingElement> _floatingElements = [];
  List<Star> _stars = [];
  List<WavePoint> _waves = [];
  List<RippleEffect> _ripples = [];
  
  final List<String> _motivationalQuotes = [
    'Adventure awaits! 🌟',
    'Collect moments, not things ✨',
    'Life is short, travel often 🌍',
    'The world is your playground 🎨',
    'Create memories everywhere 📸',
    'Wanderlust in your heart 💙',
    'Dream big, travel far 🚀',
    'Every sunset is an opportunity 🌅'
  ];

  final List<String> _weatherStates = ['☀️', '🌤️', '⛅', '🌦️', '❄️', '🌈'];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeData();
    _startTimers();
    _generateVisualElements();
  }

  void _initializeAnimations() {
    // Core animations
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // New enhanced animations
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _starController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _morphController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    );

    // Staggered animations
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _slideController.forward();
    });
  }

  void _initializeData() {
    _updateTime();
    _stepCount = 8547 + math.Random().nextInt(3000);
    _batteryLevel = 0.70 + (math.Random().nextDouble() * 0.25);
    _weatherEmoji = _weatherStates[math.Random().nextInt(_weatherStates.length)];
    _temperature = '${20 + math.Random().nextInt(15)}°C';
  }

  void _startTimers() {
    _timeUpdateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });

    _weatherTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _updateWeather();
    });

    _motivationTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
      _updateMotivationalQuote();
    });
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      _currentDate = _formatDate(now);
      // Removed automatic night mode setting - now controlled only by manual toggle
    });
  }

  void _updateWeather() {
    setState(() {
      _weatherEmoji = _weatherStates[math.Random().nextInt(_weatherStates.length)];
      _temperature = '${20 + math.Random().nextInt(15)}°C';
    });
  }

  void _updateMotivationalQuote() {
    setState(() {
      _quoteIndex = (_quoteIndex + 1) % _motivationalQuotes.length;
      _motivationalQuote = _motivationalQuotes[_quoteIndex];
    });
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return '${days[date.weekday % 7]}, ${months[date.month - 1]} ${date.day}';
  }

  void _generateVisualElements() {
    // Enhanced particles
    _particles = List.generate(35, (index) => Particle());
    
    // Floating elements
    _floatingElements = List.generate(8, (index) => FloatingElement(index));
    
    // Stars for night mode
    _stars = List.generate(50, (index) => Star());
    
    // Wave points
    _waves = List.generate(30, (index) => WavePoint(index));
    
    // Initialize ripples list
    _ripples = [];
  }

  @override
  void dispose() {
    _bgController.dispose();
    _pulseController.dispose();
    _floatingController.dispose();
    _slideController.dispose();
    _rotateController.dispose();
    _particleController.dispose();
    _breathingController.dispose();
    _waveController.dispose();
    _starController.dispose();
    _glowController.dispose();
    _morphController.dispose();
    _rippleController.dispose();
    _confettiController.dispose();
    _timeUpdateTimer.cancel();
    _weatherTimer.cancel();
    _motivationTimer.cancel();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _createRippleEffect();
    HapticFeedback.mediumImpact();
  }

  void _toggleNightMode() {
    setState(() {
      _isNightMode = !_isNightMode;
    });
  }

  void _toggleParticles() {
    setState(() {
      _showParticles = !_showParticles;
    });
    HapticFeedback.lightImpact();
  }

  void _toggleWaves() {
    setState(() {
      _showWaves = !_showWaves;
    });
    HapticFeedback.lightImpact();
  }

  void _toggleStars() {
    setState(() {
      _showStars = !_showStars;
    });
    HapticFeedback.lightImpact();
  }

  void _createRippleEffect() {
    setState(() {
      _ripples.add(RippleEffect());
    });
    _rippleController.reset();
    _rippleController.forward().then((_) {
      setState(() {
        _ripples.clear();
      });
    });
  }

  void _showEnhancedStatsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isNightMode
                  ? [Colors.grey.shade900, Colors.black87, Colors.deepPurple.shade900]
                  : [Colors.white, Colors.blue.shade50, Colors.purple.shade50],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 25,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Handle bar
                Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _isNightMode ? Colors.white54 : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Title with animation
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1 + (_pulseController.value * 0.05),
                      child: Text(
                        "📊 Enhanced Statistics",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: _isNightMode ? Colors.white : Colors.indigo,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),
                
                // Stats grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildEnhancedStatCard("🚶‍♂️", "Steps Today", _stepCount.toString(), Colors.green),
                    _buildEnhancedStatCard("🔋", "Battery", "${(_batteryLevel * 100).round()}%", Colors.orange),
                    _buildEnhancedStatCard("❤️", "Favorites", "${widget.favoriteTrips.length}", Colors.red),
                    _buildEnhancedStatCard("📱", "Sessions", "42", Colors.blue),
                    _buildEnhancedStatCard("🌍", "Countries", "15", Colors.teal),
                    _buildEnhancedStatCard("📸", "Photos", "1.2K", Colors.purple),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Weather info
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isNightMode
                          ? [Colors.grey.shade800, Colors.grey.shade700]
                          : [Colors.blue.shade100, Colors.cyan.shade50],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Current Weather",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _isNightMode ? Colors.white : Colors.indigo,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            _weatherEmoji,
                            style: const TextStyle(fontSize: 32),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _temperature,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _isNightMode ? Colors.white : Colors.indigo,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedStatCard(String emoji, String label, String value, Color color) {
    return AnimatedBuilder(
      animation: _breathingController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1 + (_breathingController.value * 0.02),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.1),
                  color.withOpacity(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _isNightMode ? Colors.white : color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: _isNightMode ? Colors.grey.shade300 : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, Object>> pages = [
      {'page': const CategoriesScreen(), 'title': 'Explore Categories'},
      {
        'page': FavoritesScreen(
          widget.favoriteTrips,
          removeFavorite: widget.removeFavorite,
        ),
        'title': 'Your Dream Destinations'
      },
    ];

    String appBarTitle = _selectedIndex == -1
        ? "✈️ TravelMagic Pro"
        : pages[_selectedIndex]['title'] as String;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: _buildSpectacularAppBar(appBarTitle),
      body: Stack(
        children: [
          _buildMagicalBackground(),
          if (_showParticles) _buildEnhancedParticleSystem(),
          if (_showWaves) _buildWaveSystem(),
          if (_showStars && _isNightMode) _buildStarField(),
          _buildRippleEffects(),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 1000),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.1),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: _selectedIndex == -1
                ? _buildSpectacularMainPage()
                : pages[_selectedIndex]['page'] as Widget,
          ),
          _buildEnhancedFloatingControls(),
          _buildConfettiWidget(),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _buildMagicalFloatingActionButton(),
      bottomNavigationBar: _buildSpectacularBottomNav(),
    );
  }

  PreferredSizeWidget _buildSpectacularAppBar(String title) {
    return AppBar(
      elevation: 0,
      centerTitle: true,
      toolbarHeight: 80,
      title: AnimatedBuilder(
        animation: Listenable.merge([_pulseController, _glowController]),
        builder: (context, child) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1 + 0.1 * _glowController.value),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.2),
                  blurRadius: 10 + (5 * _glowController.value),
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Transform.scale(
              scale: 1 + (_pulseController.value * 0.03),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(blurRadius: 8, color: Colors.black54, offset: Offset(2, 2)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      flexibleSpace: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isNightMode
                    ? [
                        Colors.deepPurple.shade900,
                        Colors.indigo.shade900,
                        Colors.black87,
                        Colors.purple.shade800.withOpacity(0.6 + 0.4 * _bgController.value)
                      ]
                    : [
                        Colors.indigo,
                        Colors.purple,
                        Colors.pink.shade400,
                        Colors.deepPurpleAccent.withOpacity(0.7 + 0.3 * _bgController.value)
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
          );
        },
      ),
      actions: [
        // Weather display
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: AnimatedBuilder(
            animation: _floatingController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, math.sin(_floatingController.value * math.pi * 2) * 2),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.2),
                        Colors.white.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_weatherEmoji, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 4),
                      Text(
                        _temperature,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        
        // Time display
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.2),
                  Colors.white.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _currentTime,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  _currentDate.split(',')[0],
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Night mode toggle
        IconButton(
          onPressed: _toggleNightMode,
          icon: Icon(
            _isNightMode ? Icons.wb_sunny : Icons.nightlight_round,
            color: Colors.white,
            size: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildMagicalBackground() {
    return AnimatedBuilder(
      animation: Listenable.merge([_bgController, _morphController]),
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(
                math.sin(_morphController.value * math.pi * 2) * 0.3,
                math.cos(_morphController.value * math.pi * 2) * 0.3,
              ),
              radius: 1.2 + (0.3 * _bgController.value),
              colors: _isNightMode
                  ? [
                      Colors.deepPurple.shade900.withOpacity(0.8),
                      Colors.black87,
                      Colors.grey.shade900,
                      Colors.indigo.shade900.withOpacity(0.7 + 0.3 * _bgController.value),
                    ]
                  : [
                      Colors.cyan.shade200,
                      Colors.indigo,
                      Colors.purple,
                      Colors.pink.shade300.withOpacity(0.8 + 0.2 * _bgController.value),
                    ],
              stops: const [0.0, 0.4, 0.7, 1.0],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEnhancedParticleSystem() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: EnhancedParticlePainter(_particles, _particleController.value, _isNightMode),
        );
      },
    );
  }

  Widget _buildWaveSystem() {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: WavePainter(_waves, _waveController.value, _isNightMode),
        );
      },
    );
  }

  Widget _buildStarField() {
    return AnimatedBuilder(
      animation: _starController,
      builder: (context, child) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: StarFieldPainter(_stars, _starController.value),
        );
      },
    );
  }

  Widget _buildRippleEffects() {
    return AnimatedBuilder(
      animation: _rippleController,
      builder: (context, child) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: RipplePainter(_ripples, _rippleController.value, _isNightMode),
        );
      },
    );
  }

  Widget _buildConfettiWidget() {
    return Align(
      alignment: Alignment.topCenter,
      child: ConfettiWidget(
        confettiController: _confettiController,
        blastDirectionality: BlastDirectionality.explosive,
        shouldLoop: false,
        colors: const [
          Colors.pink,
          Colors.orange,
          Colors.blue,
          Colors.green,
          Colors.purple,
          Colors.yellow,
          Colors.red,
          Colors.cyan
        ],
        numberOfParticles: 80,
        maxBlastForce: 25,
        minBlastForce: 8,
      ),
    );
  }

  Widget _buildEnhancedFloatingControls() {
    return Positioned(
      top: 120,
      right: 16,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _slideController,
          curve: Curves.easeOutBack,
        )),
        child: Column(
          children: [
            // Stats button
            AnimatedBuilder(
              animation: _floatingController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, math.sin(_floatingController.value * math.pi * 2) * 4),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: _isNightMode
                            ? [Colors.grey.shade800, Colors.grey.shade700]
                            : [Colors.white, Colors.grey.shade100],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (_isNightMode ? Colors.purple : Colors.indigo).withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: FloatingActionButton.small(
                      heroTag: "stats",
                      onPressed: _showEnhancedStatsModal,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      child: Icon(
                        Icons.analytics_outlined,
                        color: _isNightMode ? Colors.white : Colors.indigo,
                        size: 24,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            
            // Particles toggle
            AnimatedBuilder(
              animation: _floatingController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, math.sin((_floatingController.value + 0.3) * math.pi * 2) * 4),
                  child: FloatingActionButton.small(
                    heroTag: "particles",
                    onPressed: _toggleParticles,
                    backgroundColor: _showParticles
                        ? (_isNightMode ? Colors.purple.shade700 : Colors.purple)
                        : (_isNightMode ? Colors.grey.shade800 : Colors.grey.shade300),
                    elevation: 8,
                    child: Icon(
                      _showParticles ? Icons.scatter_plot : Icons.scatter_plot_outlined,
                      color: _showParticles ? Colors.white : Colors.grey.shade600,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            
            // Waves toggle
            AnimatedBuilder(
              animation: _floatingController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, math.sin((_floatingController.value + 0.6) * math.pi * 2) * 4),
                  child: FloatingActionButton.small(
                    heroTag: "waves",
                    onPressed: _toggleWaves,
                    backgroundColor: _showWaves
                        ? (_isNightMode ? Colors.cyan.shade700 : Colors.cyan)
                        : (_isNightMode ? Colors.grey.shade800 : Colors.grey.shade300),
                    elevation: 8,
                    child: Icon(
                      _showWaves ? Icons.waves : Icons.waves_outlined,
                      color: _showWaves ? Colors.white : Colors.grey.shade600,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            
            // Stars toggle (only visible in night mode)
            if (_isNightMode)
              AnimatedBuilder(
                animation: _floatingController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, math.sin((_floatingController.value + 0.9) * math.pi * 2) * 4),
                    child: FloatingActionButton.small(
                      heroTag: "stars",
                      onPressed: _toggleStars,
                      backgroundColor: _showStars
                          ? Colors.yellow.shade700
                          : Colors.grey.shade800,
                      elevation: 8,
                      child: Icon(
                        _showStars ? Icons.star : Icons.star_outline,
                        color: _showStars ? Colors.white : Colors.grey.shade600,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpectacularMainPage() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 40),

          // Welcome card with enhanced animation
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -1),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _slideController,
                curve: Curves.easeOutBack,
              ),
            ),
            child: AnimatedBuilder(
              animation: _glowController,
              builder: (context, child) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isNightMode
                          ? [
                              Colors.grey.shade800.withOpacity(0.9),
                              Colors.grey.shade900.withOpacity(0.8),
                            ]
                          : [
                              Colors.white.withOpacity(0.95),
                              Colors.blue.shade50.withOpacity(0.8),
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: (_isNightMode ? Colors.purple : Colors.indigo)
                          .withOpacity(0.3 + 0.2 * _glowController.value),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isNightMode ? Colors.purple : Colors.indigo)
                            .withOpacity(0.2 + 0.1 * _glowController.value),
                        blurRadius: 20 + (10 * _glowController.value),
                        offset: const Offset(0, 10),
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        "🌟 Welcome to TravelMagic Pro! 🌟",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: _isNightMode ? Colors.white : Colors.indigo,
                          shadows: [
                            Shadow(
                              color: (_isNightMode ? Colors.purple : Colors.indigo)
                                  .withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 800),
                        child: Text(
                          _motivationalQuote,
                          key: ValueKey(_motivationalQuote),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontStyle: FontStyle.italic,
                            color: _isNightMode
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Enhanced stats row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildAnimatedQuickStat(
                              "Destinations", "120+", Icons.place, Colors.red),
                          _buildAnimatedQuickStat(
                              "Reviews", "2.5K", Icons.star, Colors.amber),
                          _buildAnimatedQuickStat(
                              "Users", "10K+", Icons.people, Colors.green),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 40),

          // Rotating image with morphing effects
          AnimatedBuilder(
            animation: Listenable.merge(
                [_rotateController, _floatingController, _morphController]),
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotateController.value * 0.1,
                child: Transform.translate(
                  offset: Offset(
                    math.sin(_floatingController.value * math.pi * 2) * 15,
                    math.cos(_floatingController.value * math.pi * 2) * 8,
                  ),
                  child: Transform.scale(
                    scale: 1 + (math.sin(_morphController.value * math.pi * 2) * 0.1),
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(30 + (10 * _morphController.value)),
                        image: const DecorationImage(
                          image: NetworkImage(
                            'https://plus.unsplash.com/premium_photo-1687653089546-9b62867d9ceb?q=80&w=1170&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                          ),
                          fit: BoxFit.cover,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (_isNightMode ? Colors.purple : Colors.indigo)
                                .withOpacity(0.3 + 0.2 * _glowController.value),
                            blurRadius: 25 + (15 * _glowController.value),
                            offset: const Offset(0, 15),
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(30 + (10 * _morphController.value)),
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              (_isNightMode ? Colors.purple : Colors.indigo)
                                  .withOpacity(0.1 + 0.1 * _glowController.value),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 40),

          // Travel tips section
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isNightMode
                    ? [Colors.grey.shade800, Colors.grey.shade900]
                    : [Colors.cyan.shade50, Colors.blue.shade50],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isNightMode ? Colors.cyan.shade700 : Colors.cyan.shade300,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Text(
                  "💡 Travel Tips",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _isNightMode ? Colors.white : Colors.indigo,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTipItem("🎒", "Pack light and smart for better mobility"),
                _buildTipItem("📱", "Download offline maps before traveling"),
                _buildTipItem("💳", "Notify your bank about travel plans"),
                _buildTipItem("🏥", "Keep emergency contacts handy"),
              ],
            ),
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildAnimatedQuickStat(String label, String value, IconData icon, Color color) {
    return AnimatedBuilder(
      animation: _breathingController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1 + (_breathingController.value * 0.05),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _isNightMode ? Colors.white : Colors.indigo,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: _isNightMode ? Colors.grey.shade300 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTipItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: _isNightMode ? Colors.grey.shade300 : Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMagicalFloatingActionButton() {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseController, _glowController]),
      builder: (context, child) {
        return Transform.scale(
          scale: 1 + (_pulseController.value * 0.1),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  (_isNightMode ? Colors.purple : Colors.indigo).withOpacity(0.8),
                  (_isNightMode ? Colors.deepPurple : Colors.deepPurple).withOpacity(1.0),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: (_isNightMode ? Colors.purple : Colors.indigo)
                      .withOpacity(0.4 + 0.3 * _glowController.value),
                  blurRadius: 20 + (10 * _glowController.value),
                  spreadRadius: 5,
                ),
              ],
            ),
            child: FloatingActionButton(
              onPressed: () {
                _confettiController.play();
                _createRippleEffect();
                HapticFeedback.heavyImpact();
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: const Icon(
                Icons.celebration,
                size: 28,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpectacularBottomNav() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isNightMode
                  ? [Colors.grey.shade900, Colors.black87]
                  : [Colors.white, Colors.grey.shade50],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            border: Border(
              top: BorderSide(
                color: (_isNightMode ? Colors.purple : Colors.indigo)
                    .withOpacity(0.2 + 0.1 * _glowController.value),
                width: 2,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: BottomNavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: _isNightMode ? Colors.purple.shade300 : Colors.indigo,
            unselectedItemColor: _isNightMode ? Colors.grey.shade400 : Colors.grey.shade600,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            unselectedLabelStyle: const TextStyle(fontSize: 11),
            currentIndex: _selectedIndex == -1 ? 0 : _selectedIndex,
            onTap: _onTabTapped,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.category_outlined),
                activeIcon: Icon(Icons.category),
                label: 'Categories',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_outline),
                activeIcon: Icon(Icons.favorite),
                label: 'Favorites',
              ),
            ],
          ),
        );
      },
    );
  }
}

// Enhanced Particle class
class Particle {
  Offset position;
  Offset velocity;
  double size;
  Color color;
  double alpha;
  double rotation;
  double rotationSpeed;

  Particle()
      : position = Offset(
          math.Random().nextDouble() * 400,
          math.Random().nextDouble() * 800,
        ),
        velocity = Offset(
          (math.Random().nextDouble() - 0.5) * 2,
          (math.Random().nextDouble() - 0.5) * 2,
        ),
        size = 2 + math.Random().nextDouble() * 6,
        color = Colors.primaries[math.Random().nextInt(Colors.primaries.length)],
        alpha = 0.3 + math.Random().nextDouble() * 0.7,
        rotation = math.Random().nextDouble() * math.pi * 2,
        rotationSpeed = (math.Random().nextDouble() - 0.5) * 0.1;
}

// Floating Element class
class FloatingElement {
  Offset position;
  double phase;
  Color color;
  double size;

  FloatingElement(int index)
      : position = Offset(
          50 + (index % 4) * 100.0,
          100 + (index ~/ 4) * 150.0,
        ),
        phase = index * 0.5,
        color = Colors.primaries[index % Colors.primaries.length].withOpacity(0.3),
        size = 20 + (index % 3) * 10.0;
}

// Star class
class Star {
  Offset position;
  double brightness;
  double twinklePhase;
  double size;

  Star()
      : position = Offset(
          math.Random().nextDouble() * 400,
          math.Random().nextDouble() * 800,
        ),
        brightness = 0.3 + math.Random().nextDouble() * 0.7,
        twinklePhase = math.Random().nextDouble() * math.pi * 2,
        size = 1 + math.Random().nextDouble() * 3;
}

// Wave Point class
class WavePoint {
  double x;
  double baseY;
  double amplitude;
  double frequency;
  double phase;

  WavePoint(int index)
      : x = index * 15.0,
        baseY = 300 + math.Random().nextDouble() * 200,
        amplitude = 20 + math.Random().nextDouble() * 30,
        frequency = 0.02 + math.Random().nextDouble() * 0.01,
        phase = math.Random().nextDouble() * math.pi * 2;
}

// Ripple Effect class
class RippleEffect {
  Offset center;
  double maxRadius;
  Color color;

  RippleEffect()
      : center = Offset(
          100 + math.Random().nextDouble() * 200,
          200 + math.Random().nextDouble() * 400,
        ),
        maxRadius = 100 + math.Random().nextDouble() * 100,
        color = Colors.primaries[math.Random().nextInt(Colors.primaries.length)];
}

// Enhanced Particle Painter
class EnhancedParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;
  final bool isNightMode;

  EnhancedParticlePainter(this.particles, this.animationValue, this.isNightMode);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    for (var particle in particles) {
      // Update particle position
      particle.position += particle.velocity;
      particle.rotation += particle.rotationSpeed;
      
      // Wrap around screen
      if (particle.position.dx < 0) particle.position = Offset(size.width, particle.position.dy);
      if (particle.position.dx > size.width) particle.position = Offset(0, particle.position.dy);
      if (particle.position.dy < 0) particle.position = Offset(particle.position.dx, size.height);
      if (particle.position.dy > size.height) particle.position = Offset(particle.position.dx, 0);
      
      paint.color = particle.color.withOpacity(particle.alpha * (0.5 + 0.5 * math.sin(animationValue * math.pi * 2)));
      
      canvas.save();
      canvas.translate(particle.position.dx, particle.position.dy);
      canvas.rotate(particle.rotation);
      canvas.drawCircle(Offset.zero, particle.size, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Wave Painter
class WavePainter extends CustomPainter {
  final List<WavePoint> waves;
  final double animationValue;
  final bool isNightMode;

  WavePainter(this.waves, this.animationValue, this.isNightMode);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = (isNightMode ? Colors.cyan : Colors.blue).withOpacity(0.3);

    final path = Path();
    
    for (int i = 0; i < waves.length; i++) {
      final wave = waves[i];
      final y = wave.baseY + 
          wave.amplitude * math.sin(wave.frequency * wave.x + animationValue * math.pi * 2 + wave.phase);
      
      if (i == 0) {
        path.moveTo(wave.x, y);
      } else {
        path.lineTo(wave.x, y);
      }
    }
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Star Field Painter
class StarFieldPainter extends CustomPainter {
  final List<Star> stars;
  final double animationValue;

  StarFieldPainter(this.stars, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    for (var star in stars) {
      final twinkle = math.sin(animationValue * math.pi * 2 + star.twinklePhase);
      final alpha = star.brightness * (0.5 + 0.5 * twinkle);
      
      paint.color = Colors.white.withOpacity(alpha);
      canvas.drawCircle(star.position, star.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Ripple Painter
class RipplePainter extends CustomPainter {
  final List<RippleEffect> ripples;
  final double animationValue;
  final bool isNightMode;

  RipplePainter(this.ripples, this.animationValue, this.isNightMode);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    for (var ripple in ripples) {
      final radius = ripple.maxRadius * animationValue;
      final alpha = 1.0 - animationValue;
      
      paint.color = ripple.color.withOpacity(alpha * 0.6);
      canvas.drawCircle(ripple.center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
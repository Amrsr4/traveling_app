import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../screens/filters_screen.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  _AppDrawerState createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _slideController;
  late AnimationController _particleController;
  late Animation<Color?> _gradientAnimation;
  late Animation<double> _slideAnimation;
  late List<Animation<Offset>> _itemAnimations;
  int _selectedIndex = -1;
  bool _isDrawerOpen = false;
  List<Particle> particles = [];

  @override
  void initState() {
    super.initState();
    
    // Main gradient animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // Slide animation for menu items
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Particle animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _gradientAnimation = ColorTween(
      begin: const Color(0xFF6366F1), 
      end: const Color(0xFF8B5CF6)
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    );

    // Staggered animations for menu items
    _itemAnimations = List.generate(5, (index) {
      return Tween<Offset>(
        begin: const Offset(-1.0, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _slideController,
        curve: Interval(
          index * 0.1,
          0.5 + (index * 0.1),
          curve: Curves.elasticOut,
        ),
      ));
    });

    // Initialize particles
    _initializeParticles();
    
    // Start animations when drawer opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _slideController.forward();
        setState(() {
          _isDrawerOpen = true;
        });
      }
    });
  }

  void _initializeParticles() {
    particles = List.generate(15, (index) {
      return Particle(
        x: math.Random().nextDouble() * 300,
        y: math.Random().nextDouble() * 600,
        size: math.Random().nextDouble() * 4 + 2,
        speed: math.Random().nextDouble() * 2 + 1,
        opacity: math.Random().nextDouble() * 0.5 + 0.2,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _slideController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  // Safe navigation method with error handling
  void _navigateToScreen(String routeName, {Object? arguments}) async {
    try {
      // Close drawer first
      Navigator.of(context).pop();
      
      // Small delay for smooth transition
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (mounted) {
        // Different navigation approaches based on route
        switch (routeName) {
          case '/':
            Navigator.of(context).pushReplacementNamed('/');
            break;
          case '/favorites':
            // Try named route first, fallback to direct navigation
            try {
              Navigator.of(context).pushNamed('/favorites', arguments: arguments);
            } catch (e) {
              print('Named route failed, trying alternative navigation: $e');
              // Alternative navigation approach
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => Scaffold(
                    appBar: AppBar(title: const Text('Favorites')),
                    body: const Center(
                      child: Text('Favorites Screen - Route not configured properly'),
                    ),
                  ),
                ),
              );
            }
            break;
          case '/filters':
            Navigator.of(context).pushNamed(FiltersScreen.screenRoute);
            break;
          default:
            try {
              Navigator.of(context).pushNamed(routeName, arguments: arguments);
            } catch (e) {
              print('Navigation failed for route $routeName: $e');
              // Show error snackbar
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Screen not available: ${routeName.replaceAll('/', '').replaceAll('-', ' ').toUpperCase()}'),
                  backgroundColor: Colors.orange,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            }
        }
      }
    } catch (e) {
      print('Navigation error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Navigation error occurred'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Widget buildEnhancedListTile(
    String title,
    IconData icon,
    String routeName, {
    int index = -1,
    Object? arguments,
  }) {
    final bool isSelected = _selectedIndex == index;

    return SlideTransition(
      position: index < _itemAnimations.length ? _itemAnimations[index] : _itemAnimations.last,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ] : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: GestureDetector(
              onTap: () {
                // Haptic feedback
                HapticFeedback.lightImpact();
                
                setState(() {
                  _selectedIndex = index;
                });
                
                // Delay navigation for smooth animation
                Future.delayed(const Duration(milliseconds: 150), () {
                  _navigateToScreen(routeName, arguments: arguments);
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [
                            Colors.blue.withOpacity(0.8),
                            Colors.purple.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.1),
                            Colors.white.withOpacity(0.05),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected 
                        ? Colors.white.withOpacity(0.3)
                        : Colors.white.withOpacity(0.1),
                    width: 1.5,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20, 
                    vertical: 8,
                  ),
                  leading: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    transform: Matrix4.identity()
                      ..scale(isSelected ? 1.1 : 1.0)
                      ..rotateZ(isSelected ? 0.1 : 0.0),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? Colors.white.withOpacity(0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: isSelected ? Colors.white : Colors.black87,
                        size: 24,
                      ),
                    ),
                  ),
                  title: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    style: TextStyle(
                      fontSize: isSelected ? 18 : 16,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? Colors.white : Colors.black87,
                      letterSpacing: isSelected ? 0.5 : 0,
                    ),
                    child: Text(title),
                  ),
                  trailing: AnimatedRotation(
                    turns: isSelected ? 0.25 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      color: isSelected ? Colors.white70 : Colors.black54,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF8FAFC),
              Color(0xFFF1F5F9),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Enhanced Header with particles and glassmorphism
            Stack(
              children: [
                // Background container with fixed height
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: const BoxDecoration(),
                ),
                
                // Animated gradient background
                AnimatedBuilder(
                  animation: _gradientAnimation,
                  builder: (context, child) => Container(
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF667EEA),
                          _gradientAnimation.value ?? const Color(0xFF764BA2),
                          const Color(0xFF667EEA),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
                
                // Animated particles
                SizedBox(
                  height: 120,
                  child: AnimatedBuilder(
                    animation: _particleController,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: ParticlePainter(
                          particles, 
                          _particleController.value,
                        ),
                        size: const Size.fromHeight(120),
                      );
                    },
                  ),
                ),
                
                // Glassmorphism overlay
                Container(
                  height: 120,
                  child: ClipRRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.1),
                              Colors.white.withOpacity(0.05),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Header content
                Container(
                  height: 120,
                  padding: const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: _slideAnimation,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.explore,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 6),
                      
                      Flexible(
                        child: FadeTransition(
                          opacity: _slideAnimation,
                          child: const Text(
                            'Your Travel Guide',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              height: 1.0,
                              shadows: [
                                Shadow(
                                  color: Colors.black26,
                                  offset: Offset(0, 1),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      Flexible(
                        child: FadeTransition(
                          opacity: _slideAnimation,
                          child: Text(
                            'Explore • Discover • Travel',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Enhanced menu items with improved navigation
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  buildEnhancedListTile(
                    'Trips',
                    Icons.card_travel_rounded,
                    '/',
                    index: 0,
                  ),
                  buildEnhancedListTile(
                    'Filters',
                    Icons.tune_rounded,
                    '/filters',
                    index: 1,
                  ),
                  buildEnhancedListTile(
                    'Favorites',
                    Icons.favorite_rounded,
                    '/favorites',
                    index: 2,
                  ),
                  buildEnhancedListTile(
                    'Booked Trips',
                    Icons.book_online_rounded,
                    '/booked-trips',
                    index: 3,
                  ),
                  buildEnhancedListTile(
                    'Canceled Trips',
                    Icons.cancel_rounded,
                    '/canceled-trips',
                    index: 4,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Enhanced footer section
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue.withOpacity(0.1),
                          Colors.purple.withOpacity(0.1),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.blue.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.local_offer_rounded,
                          color: Colors.blue.shade700,
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Special Offers',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Discover amazing deals!',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Particle class for background animation
class Particle {
  double x, y, size, speed, opacity;
  
  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

// Custom painter for particles
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;

  ParticlePainter(this.particles, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (var particle in particles) {
      // Update particle position
      particle.y = (particle.y + particle.speed) % size.height;
      particle.x = particle.x + math.sin(animationValue * 2 * math.pi + particle.y / 100) * 0.5;
      
      // Wrap around screen
      if (particle.x < 0) particle.x = size.width;
      if (particle.x > size.width) particle.x = 0;

      paint.color = Colors.white.withOpacity(particle.opacity);
      canvas.drawCircle(
        Offset(particle.x, particle.y),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:traveling_app/models/trip.dart';
import 'package:traveling_app/widgets/trip_item.dart';

class FavoritesScreen extends StatefulWidget {
  final List<Trip> favoriteTrips;
  final Function(String) removeFavorite;

  const FavoritesScreen(
    this.favoriteTrips, {
    super.key,
    required this.removeFavorite,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _floatingController;
  late AnimationController _listController;
  late AnimationController _heartbeatController;
  
  late Animation<Color?> _colorAnimation;
  late Animation<double> _floatingAnimation;
  late Animation<double> _listAnimation;
  late Animation<double> _heartbeatAnimation;
  late Animation<double> _scaleAnimation;

  ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    
    // Gradient animation for app bar
    _gradientController = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 4)
    )..repeat(reverse: true);
    
    // Floating animation for empty state
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2)
    )..repeat(reverse: true);
    
    // List entrance animation
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200)
    );
    
    // Heartbeat animation for title
    _heartbeatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800)
    )..repeat(reverse: true);

    // Setup animations
    _colorAnimation = ColorTween(
      begin: const Color(0xFF667eea),
      end: const Color(0xFFf093fb)
    ).animate(CurvedAnimation(
      parent: _gradientController,
      curve: Curves.easeInOut
    ));

    _floatingAnimation = Tween<double>(
      begin: -10.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut
    ));

    _listAnimation = CurvedAnimation(
      parent: _listController,
      curve: Curves.elasticOut
    );

    _heartbeatAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _heartbeatController,
      curve: Curves.easeInOut
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _listController,
      curve: Curves.elasticOut
    ));

    // Start animations
    if (widget.favoriteTrips.isNotEmpty) {
      _listController.forward();
    }

    // Scroll listener for dynamic app bar
    _scrollController.addListener(() {
      if (_scrollController.offset > 50 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 50 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _floatingController.dispose();
    _listController.dispose();
    _heartbeatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshFavorites() async {
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 1500));
    setState(() {});
    
    // Show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.refresh, color: Colors.white),
              const SizedBox(width: 10),
              const Text('Favorites refreshed! ✨'),
            ],
          ),
          backgroundColor: Colors.green.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _onFavoriteRemoved(Trip trip) {
    HapticFeedback.mediumImpact();
    widget.removeFavorite(trip.id);
    
    // Show undo snackbar with glass morphism effect
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.favorite_border, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${trip.title} removed from favorites',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.pinkAccent,
          onPressed: () {
            // Add back to favorites logic would go here
            HapticFeedback.selectionClick();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoriteTrips = widget.favoriteTrips;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _isScrolled ? Colors.white.withOpacity(0.95) : Colors.transparent,
        title: AnimatedBuilder(
          animation: _heartbeatAnimation,
          builder: (context, child) => Transform.scale(
            scale: _heartbeatAnimation.value,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [Colors.pink.shade400, Colors.red.shade600],
                  ).createShader(bounds),
                  child: const Text(
                    "Your Favorites",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.favorite,
                  color: Colors.pink.shade400,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
        flexibleSpace: AnimatedBuilder(
          animation: _colorAnimation,
          builder: (context, child) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _colorAnimation.value ?? const Color(0xFF667eea),
                  const Color(0xFF764ba2),
                  const Color(0xFFf093fb),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),
        centerTitle: true,
        actions: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Icon(
                  Icons.sort,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              onPressed: () {
                HapticFeedback.selectionClick();
                // Add sorting functionality
              },
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.grey.shade50,
              Colors.white,
            ],
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        child: favoriteTrips.isEmpty
            ? _buildEmptyState()
            : _buildFavoritesList(favoriteTrips),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: AnimatedBuilder(
        animation: _floatingAnimation,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, _floatingAnimation.value),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Lottie.asset(
                  'assets/empty.json',
                  width: 180,
                  repeat: true,
                ),
              ),
              const SizedBox(height: 32),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [Colors.purple.shade400, Colors.pink.shade400],
                ).createShader(bounds),
                child: const Text(
                  'No favorites yet!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Start exploring and add some amazing trips',
                style: TextStyle(
                  fontSize: 16, 
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.explore, color: Colors.orange.shade400, size: 20),
                  const SizedBox(width: 6),
                  Icon(Icons.favorite, color: Colors.pink.shade400, size: 20),
                  const SizedBox(width: 6),
                  Icon(Icons.flight, color: Colors.blue.shade400, size: 20),
                ],
              ),
              const SizedBox(height: 40),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade400, Colors.pink.shade400],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.explore, color: Colors.white),
                      const SizedBox(width: 8),
                      const Text(
                        'Start Exploring',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavoritesList(List<Trip> favoriteTrips) {
    return RefreshIndicator(
      onRefresh: _refreshFavorites,
      color: Colors.purple.shade400,
      backgroundColor: Colors.white,
      strokeWidth: 3,
      child: AnimatedBuilder(
        animation: _listAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: ListView.builder(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 80,
              bottom: 20,
              left: 16,
              right: 16,
            ),
            itemCount: favoriteTrips.length + 1,
            itemBuilder: (ctx, index) {
              if (index == 0) {
                return _buildStatsHeader(favoriteTrips.length);
              }
              
              final trip = favoriteTrips[index - 1];
              final animationDelay = (index - 1) * 0.1;
              
              return TweenAnimationBuilder<double>(
                duration: Duration(milliseconds: 600 + (index * 100)),
                tween: Tween(begin: 0.0, end: 1.0),
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, 50 * (1 - value)),
                    child: Opacity(
                      opacity: value,
                      child: _buildTripCard(trip, index - 1),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatsHeader(int count) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.purple.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade400, Colors.pink.shade400],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.favorite, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count Favorite${count != 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  'Swipe left to remove',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.swipe_left, color: Colors.grey.shade400),
        ],
      ),
    );
  }

  Widget _buildTripCard(Trip trip, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Dismissible(
        key: ValueKey(trip.id),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.red.shade400, Colors.red.shade600],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.delete_sweep, color: Colors.white, size: 32),
              const SizedBox(height: 4),
              const Text(
                'Remove',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        onDismissed: (_) => _onFavoriteRemoved(trip),
        child: Hero(
          tag: trip.id,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.purple.withOpacity(0.05),
                  blurRadius: 25,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: TripItem(
                id: trip.id,
                title: trip.title,
                imageUrl: trip.imageUrl,
                duration: trip.duration,
                tripType: trip.tripType,
                season: trip.season,
                removeItem: (_) {},
                trip: trip,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
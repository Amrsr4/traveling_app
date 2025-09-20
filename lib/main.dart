import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:traveling_app/app_data.dart';
import 'package:traveling_app/models/trip.dart';
import 'package:traveling_app/providers/auth_provider.dart';
import 'package:traveling_app/screens/category_trips_screen.dart';
import 'package:traveling_app/screens/tabs_screen.dart';
import 'package:traveling_app/screens/trip_detail_screen.dart';
import 'package:traveling_app/screens/signup_screen.dart';
import 'package:traveling_app/screens/filters_screen.dart';
import 'package:traveling_app/screens/favorites_screen.dart';
import 'package:traveling_app/screens/booked_trips_screen.dart';
import 'package:traveling_app/screens/canceled_trips_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TripProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

// Enhanced trip provider for better state management
class TripProvider extends ChangeNotifier {
  Map<String, bool> _filters = {
    'summer': false,
    'winter': false,
    'family': false,
  };

  List<Trip> _availableTrips = Trips_data;
  final List<Trip> _favoriteTrips = [];
  final List<Trip> _bookedTrips = [];
  final List<Trip> _canceledTrips = [];

  // Getters
  Map<String, bool> get filters => _filters;
  List<Trip> get availableTrips => _availableTrips;
  List<Trip> get favoriteTrips => _favoriteTrips;
  List<Trip> get bookedTrips => _bookedTrips;
  List<Trip> get canceledTrips => _canceledTrips;

  void changeFilters(Map<String, bool> filterData) {
    _filters = filterData;
    
    _availableTrips = Trips_data.where((trip) {
      if (_filters['summer'] == true && !trip.isInSummer) return false;
      if (_filters['winter'] == true && !trip.isInWinter) return false;
      if (_filters['family'] == true && !trip.isForFamilies) return false;
      return true;
    }).toList();
    
    notifyListeners();
  }

  void toggleFavorite(String tripId) {
    final existingIndex = _favoriteTrips.indexWhere((trip) => trip.id == tripId);

    if (existingIndex >= 0) {
      _favoriteTrips.removeAt(existingIndex);
    } else {
      final trip = Trips_data.firstWhere((trip) => trip.id == tripId);
      _favoriteTrips.add(trip);
    }
    notifyListeners();
  }

  bool isFavorite(String tripId) {
    return _favoriteTrips.any((trip) => trip.id == tripId);
  }

  void removeFavorite(String tripId) {
    _favoriteTrips.removeWhere((trip) => trip.id == tripId);
    notifyListeners();
  }

  void bookTrip(String tripId) {
    final selectedTrip = Trips_data.firstWhere((trip) => trip.id == tripId);
    if (!_bookedTrips.any((trip) => trip.id == tripId)) {
      _bookedTrips.add(selectedTrip);
      // Remove from canceled if it was there
      _canceledTrips.removeWhere((trip) => trip.id == tripId);
      notifyListeners();
    }
  }

  void cancelTrip(String tripId) {
    final selectedTrip = Trips_data.firstWhere((trip) => trip.id == tripId);
    if (!_canceledTrips.any((trip) => trip.id == tripId)) {
      _canceledTrips.add(selectedTrip);
      // Remove from booked trips
      _bookedTrips.removeWhere((trip) => trip.id == tripId);
      notifyListeners();
    }
  }

  void removeBookedTrip(String tripId) {
    _bookedTrips.removeWhere((trip) => trip.id == tripId);
    notifyListeners();
  }

  void removeCanceledTrip(String tripId) {
    _canceledTrips.removeWhere((trip) => trip.id == tripId);
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, TripProvider>(
      builder: (context, auth, tripProvider, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Travel App',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            fontFamily: 'Roboto',
            appBarTheme: AppBarTheme(
              elevation: 0,
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.black87,
              titleTextStyle: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            // <-- Updated to CardThemeData to match current Flutter SDK expectations
            cardTheme: CardThemeData(
              color: Colors.white,
              margin: const EdgeInsets.all(8),
              elevation: 6,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          home: auth.isLoggedIn
              ? TabsScreen(
                  favoriteTrips: tripProvider.favoriteTrips,
                  removeFavorite: tripProvider.removeFavorite,
                )
              : const SignupScreen(),
          onGenerateRoute: (settings) => _generateRoute(settings, tripProvider),
          // Fallback routes for better navigation handling
          routes: _buildRoutes(tripProvider),
          onUnknownRoute: (settings) {
            // Fallback route for unknown paths
            return MaterialPageRoute(
              builder: (context) => Scaffold(
                appBar: AppBar(
                  title: const Text('Page Not Found'),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Page Not Found',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'The page you\'re looking for doesn\'t exist.',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).pushReplacementNamed('/'),
                        icon: const Icon(Icons.home),
                        label: const Text('Go Home'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Enhanced route generation with error handling
  Route<dynamic>? _generateRoute(RouteSettings settings, TripProvider tripProvider) {
    try {
      switch (settings.name) {
        case '/':
          return MaterialPageRoute(
            builder: (context) => Consumer<AuthProvider>(
              builder: (context, auth, _) => auth.isLoggedIn
                  ? TabsScreen(
                      favoriteTrips: tripProvider.favoriteTrips,
                      removeFavorite: tripProvider.removeFavorite,
                    )
                  : const SignupScreen(),
            ),
            settings: settings,
          );
          
        case '/favorites':
          return PageRouteBuilder(
            settings: settings,
            pageBuilder: (context, animation, secondaryAnimation) =>
                FavoritesScreen(
                  tripProvider.favoriteTrips,
                  removeFavorite: tripProvider.removeFavorite,
                ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              const curve = Curves.easeInOutCubic;

              var tween = Tween(begin: begin, end: end).chain(
                CurveTween(curve: curve),
              );

              return SlideTransition(
                position: animation.drive(tween),
                child: FadeTransition(opacity: animation, child: child),
              );
            },
          );

        case '/booked-trips':
          return PageRouteBuilder(
            settings: settings,
            pageBuilder: (context, animation, secondaryAnimation) =>
                BookedTripsScreen(tripProvider.bookedTrips),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
                child: child,
              );
            },
          );

        case '/canceled-trips':
          return PageRouteBuilder(
            settings: settings,
            pageBuilder: (context, animation, secondaryAnimation) =>
                CanceledTripsScreen(tripProvider.canceledTrips),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
                child: child,
              );
            },
          );

        default:
          return null;
      }
    } catch (e) {
      debugPrint('Route generation error: $e');
      return null;
    }
  }

  // Build standard routes as fallback
  Map<String, WidgetBuilder> _buildRoutes(TripProvider tripProvider) {
    return {
      CategoryTripsScreen.screenRoute: (ctx) =>
          CategoryTripsScreen(tripProvider.availableTrips),
      TripDetailScreen.screenRoute: (ctx) => TripDetailScreen(
            toggleFavorite: tripProvider.toggleFavorite,
            isFavorite: tripProvider.isFavorite,
            bookTrip: tripProvider.bookTrip,
            cancelTrip: tripProvider.cancelTrip,
          ),
      FiltersScreen.screenRoute: (ctx) =>
          FiltersScreen(tripProvider.filters, tripProvider.changeFilters),
      '/favorites': (ctx) => FavoritesScreen(
            tripProvider.favoriteTrips,
            removeFavorite: tripProvider.removeFavorite,
          ),
      '/booked-trips': (ctx) => BookedTripsScreen(tripProvider.bookedTrips),
      '/canceled-trips': (ctx) => CanceledTripsScreen(tripProvider.canceledTrips),
    };
  }
}

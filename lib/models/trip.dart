import 'package:latlong2/latlong.dart';

enum TripType {
  Exploration,
  Recovery,
  Activities,
  Therapy,
  Cultural,
  Adventure,
  Wellness,
  Photography,
}

enum Season {
  Winter,
  Spring,
  Summer,
  Autumn,
}

enum DifficultyLevel {
  Beginner,
  Intermediate,
  Advanced,
  Expert,
}

enum AccessibilityLevel {
  FullyAccessible,
  PartiallyAccessible,
  LimitedAccessibility,
  NotAccessible,
}

/// Weather information for the trip
class WeatherInfo {
  final double avgTemperature; // in Celsius
  final String description;
  final int humidityPercentage;
  final List<String> whatToBring;

  WeatherInfo({
    required this.avgTemperature,
    required this.description,
    required this.humidityPercentage,
    required this.whatToBring,
  });
}

/// Health benefits and medical considerations
class HealthBenefits {
  final List<String> physicalBenefits;
  final List<String> mentalHealthBenefits;
  final List<String> recommendedFor; // Medical conditions this trip helps with
  final List<String> medicalPrecautions;
  final bool requiresMedicalClearance;

  HealthBenefits({
    required this.physicalBenefits,
    required this.mentalHealthBenefits,
    required this.recommendedFor,
    required this.medicalPrecautions,
    this.requiresMedicalClearance = false,
  });
}

/// Accommodation details
class Accommodation {
  final String name;
  final String type; // Hotel, Resort, Camping, etc.
  final int starRating;
  final List<String> amenities;
  final bool hasWiFi;
  final bool petFriendly;
  final double latitude;
  final double longitude;

  Accommodation({
    required this.name,
    required this.type,
    required this.starRating,
    required this.amenities,
    this.hasWiFi = true,
    this.petFriendly = false,
    required this.latitude,
    required this.longitude,
  });
}

/// Meal information
class MealPlan {
  final String mealType; // Breakfast, Lunch, Dinner, All-inclusive
  final List<String> cuisineTypes;
  final bool vegetarianOptions;
  final bool veganOptions;
  final bool glutenFreeOptions;
  final List<String> specialDiets; // Keto, Mediterranean, etc.

  MealPlan({
    required this.mealType,
    required this.cuisineTypes,
    this.vegetarianOptions = true,
    this.veganOptions = false,
    this.glutenFreeOptions = false,
    this.specialDiets = const [],
  });
}

/// Transportation details
class Transportation {
  final String type; // Bus, Flight, Train, Car, etc.
  final bool includedInPrice;
  final String departureLocation;
  final String arrivalLocation;
  final Duration travelTime;

  Transportation({
    required this.type,
    required this.includedInPrice,
    required this.departureLocation,
    required this.arrivalLocation,
    required this.travelTime,
  });
}

/// Review model (enhanced)
class Review {
  final String reviewerId;
  final String reviewerName;
  final int rating; // 1–5 stars
  final String comment;
  final DateTime reviewDate;
  final List<String> photos; // URLs to review photos
  final bool isVerifiedTraveler;
  final Map<String, int> categoryRatings; // Food: 5, Service: 4, etc.

  Review({
    required this.reviewerId,
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.reviewDate,
    this.photos = const [],
    this.isVerifiedTraveler = false,
    this.categoryRatings = const {},
  });
}

/// Program Location model (enhanced)
class ProgramLocation {
  final String title;
  final String description;
  final double lat;
  final double lng;
  final Duration timeSpent;
  final List<String> activities;
  final bool requiresTicket;
  final double? ticketPrice;

  ProgramLocation({
    required this.title,
    required this.description,
    required this.lat,
    required this.lng,
    required this.timeSpent,
    required this.activities,
    this.requiresTicket = false,
    this.ticketPrice,
  });
}

/// Enhanced Trip class
class Trip {
  final String id;
  final List<String> categories;
  final String title;
  final String description;
  final String imageUrl;
  final List<String> galleryImages;
  final List<String> activities;
  final List<String> program;
  final int duration;
  final TripType tripType;
  final Season season;
  final int price;
  final LatLng location;

  // Enhanced properties
  final DifficultyLevel difficultyLevel;
  final AccessibilityLevel accessibilityLevel;
  final int maxGroupSize;
  final int minAge;
  final bool requiresGuide;
  final List<String> languages; // Languages available for guides
  final String cancellationPolicy;
  
  // Health and wellness
  final HealthBenefits healthBenefits;
  final WeatherInfo weatherInfo;
  
  // Accommodation and services
  final List<Accommodation> accommodations;
  final List<MealPlan> mealPlans;
  final List<Transportation> transportation;
  
  // Enhanced location data
  final String country;
  final String region;
  final String timezone;

  // Existing properties
  final bool isInSummer;
  final bool isInWinter;
  final bool isForFamilies;
  final List<Review> reviews;
  final double latitude;
  final double longitude;
  final List<ProgramLocation> programLocations;

  // New features
  final bool isEcoFriendly;
  final bool hasEmergencySupport;
  final List<String> includedItems; // What's included in the price
  final List<String> notIncluded; // What's NOT included
  final DateTime? earlyBirdDeadline;
  final double? earlyBirdDiscount;
  final bool isPopular;
  final bool isNewTrip;
  final double sustainabilityScore; // 0-10 environmental impact score

  Trip({
    required this.id,
    required this.categories,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.galleryImages = const [],
    required this.activities,
    required this.program,
    required this.duration,
    required this.tripType,
    required this.season,
    required this.price,
    LatLng? location,
    required this.difficultyLevel,
    this.accessibilityLevel = AccessibilityLevel.PartiallyAccessible,
    this.maxGroupSize = 20,
    this.minAge = 0,
    this.requiresGuide = false,
    this.languages = const ['English'],
    this.cancellationPolicy = 'Free cancellation up to 24 hours before',
    required this.healthBenefits,
    required this.weatherInfo,
    this.accommodations = const [],
    this.mealPlans = const [],
    this.transportation = const [],
    required this.country,
    required this.region,
    required this.timezone,
    this.isInSummer = false,
    this.isInWinter = false,
    this.isForFamilies = false,
    List<Review>? reviews,
    required this.latitude,
    required this.longitude,
    this.programLocations = const [],
    this.isEcoFriendly = false,
    this.hasEmergencySupport = true,
    this.includedItems = const [],
    this.notIncluded = const [],
    this.earlyBirdDeadline,
    this.earlyBirdDiscount,
    this.isPopular = false,
    this.isNewTrip = false,
    this.sustainabilityScore = 5.0,
  })  : location = location ?? LatLng(latitude, longitude),
        reviews = reviews ?? [];

  /// Average rating
  double get averageRating {
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold<int>(0, (sum, rev) => sum + rev.rating);
    return total / reviews.length;
  }

  /// Rating breakdown 1–5
  Map<int, int> get ratingBreakdown {
    final breakdown = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final rev in reviews) {
      breakdown[rev.rating] = breakdown[rev.rating]! + 1;
    }
    return breakdown;
  }

  /// Get current price (with early bird discount if applicable)
  double get currentPrice {
    if (earlyBirdDeadline != null && 
        earlyBirdDiscount != null && 
        DateTime.now().isBefore(earlyBirdDeadline!)) {
      return price * (1 - earlyBirdDiscount! / 100);
    }
    return price.toDouble();
  }

  /// Check if trip is suitable for medical recovery
  bool get isSuitableForRecovery {
    return tripType == TripType.Recovery || 
           tripType == TripType.Therapy ||
           tripType == TripType.Wellness;
  }

  /// Get difficulty description
  String get difficultyDescription {
    switch (difficultyLevel) {
      case DifficultyLevel.Beginner:
        return 'Easy - No experience required';
      case DifficultyLevel.Intermediate:
        return 'Moderate - Some experience helpful';
      case DifficultyLevel.Advanced:
        return 'Challenging - Good fitness required';
      case DifficultyLevel.Expert:
        return 'Expert - Excellent fitness essential';
    }
  }

  /// Get accessibility description
  String get accessibilityDescription {
    switch (accessibilityLevel) {
      case AccessibilityLevel.FullyAccessible:
        return 'Fully wheelchair accessible';
      case AccessibilityLevel.PartiallyAccessible:
        return 'Limited accessibility features';
      case AccessibilityLevel.LimitedAccessibility:
        return 'Some accessibility challenges';
      case AccessibilityLevel.NotAccessible:
        return 'Not suitable for mobility impairments';
    }
  }

  /// Calculate total value score (price vs features)
  double get valueScore {
    double score = 5.0; // Base score
    
    // Add points for included features
    if (isEcoFriendly) score += 0.5;
    if (hasEmergencySupport) score += 0.5;
    if (healthBenefits.physicalBenefits.isNotEmpty) score += 0.5;
    if (accommodations.isNotEmpty) score += 1.0;
    if (mealPlans.isNotEmpty) score += 0.5;
    if (transportation.any((t) => t.includedInPrice)) score += 1.0;
    
    // Adjust for price range
    if (price < 300) score += 1.0;
    else if (price > 1000) score -= 0.5;
    
    return score.clamp(0.0, 10.0);
  }

  /// Get seasonal availability
  List<Season> get availableSeasons {
    List<Season> seasons = [];
    if (isInSummer) seasons.add(Season.Summer);
    if (isInWinter) seasons.add(Season.Winter);
    // Add spring/autumn based on trip type
    if (tripType == TripType.Exploration || tripType == TripType.Cultural) {
      seasons.addAll([Season.Spring, Season.Autumn]);
    }
    return seasons;
  }
}
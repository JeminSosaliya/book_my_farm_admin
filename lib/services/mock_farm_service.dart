import 'dart:convert';
import '../models/farm.dart';

class MockFarmService {
  // Mock data as a JSON string
  static const String _mockJson = '''
  {
    "status": true,
    "message": "Farmhouses fetched successfully",
    "data": [
      {
        "id": "F001",
        "name": "Green Valley Retreat",
        "description": "A peaceful farmhouse surrounded by nature, perfect for weekend getaways.",
        "normalPrice": 120.00,
        "holidayPrice": 180.00,
        "normalDeposit": 60.00,
        "holidayDeposit": 90.00,
        "area": 1500.00,
        "propertyType": "Farmhouse",
        "gatheringCapacity": 60,
        "sleepingCapacity": 25,
        "bathrooms": 5,
        "bedrooms": 7,
        "capacity": 35,
        "checkInTime": "11:00 AM",
        "checkOutTime": "10:00 PM",
        
        "securityDeposit": 250.00,
        "amenities": [
          "Swimming Pool",
          "WiFi",
          "BBQ Area",
          "Parking",
          "Garden",
          "Kids Zone",
          "Pet Friendly",
          "Outdoor Games",
          "Private Cook",
          "CCTV Security"
        ],
        "contact": {
          "phone": "+919876543210",
          "email": "owner@greenvalley.com"
        },
        "address": {
          "street": "Plot 15, Dumas Road",
          "city": "Surat",
          "state": "Gujarat",
          "country": "India",
          "zipCode": "395007"
        },
        "location": {
          "latitude": 21.1702,
          "longitude": 72.8311
        },
        "houseRules": {
          "couples": true,
          "pets": true,
          "nonVeg": true,
          "smoking": false,
          "decoration": true,
          "bachelors": false
        },
        "images": [
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0",
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0",
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0"
        ],
        "video": "https://drive.google.com/uc?id=greenvalley-video",
        "status": "active",
        "averageRating": 4.5,
        "reviews": [
          {
            "name": "Ravi Patel",
            "rating": 5,
            "comment": "Amazing place to relax with friends!",
            "timestamp": "2024-04-10T14:32:00"
          },
          {
            "name": "Sneha Mehta",
            "rating": 4,
            "comment": "Great service and clean rooms. Pool was perfect.",
            "timestamp": "2024-03-20T10:00:00"
          }
        ],
        "createdAt": "2024-03-15T10:30:00Z"
      },
      {
        "id": "F002",
        "name": "Sunset Serenity Farm",
        "description": "Enjoy breathtaking sunset views with modern amenities and spacious lawns.",
        "normalPrice": 140.00,
        "holidayPrice": 190.00,
        "normalDeposit": 70.00,
        "holidayDeposit": 100.00,
        "area": 1800.00,
        "propertyType": "Farmhouse",
        "gatheringCapacity": 70,
        "sleepingCapacity": 30,
        "bathrooms": 6,
        "bedrooms": 8,
        "capacity": 40,
        "checkInTime": "10:00 AM",
        "checkOutTime": "09:00 PM",
       
        "securityDeposit": 300.00,
        "amenities": [
          "Swimming Pool",
          "Garden",
          "Private Theater",
          "WiFi",
          "Parking",
          "Horse Riding",
          "Fishing",
          "Gazebo",
          "Night Lighting"
        ],
        "contact": {
          "phone": "+919912345678",
          "email": "info@sunsetserenity.com"
        },
        "address": {
          "street": "Sunview Road, Olpad",
          "city": "Surat",
          "state": "Gujarat",
          "country": "India",
          "zipCode": "395005"
        },
        "location": {
          "latitude": 21.2038,
          "longitude": 72.8650
        },
        "houseRules": {
          "couples": true,
          "pets": false,
          "nonVeg": true,
          "smoking": true,
          "decoration": true,
          "bachelors": true
        },
         "images": [
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0",
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0",
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0"
        ],
        "video": "https://drive.google.com/uc?id=sunsetserenity-video",
        "status": "active",
        "averageRating": 4.5,
        "reviews": [
          {
            "name": "Ravi Patel",
            "rating": 5,
            "comment": "Amazing place to relax with friends!",
            "timestamp": "2024-04-10T14:32:00"
          },
          {
            "name": "Sneha Mehta",
            "rating": 4,
            "comment": "Great service and clean rooms. Pool was perfect.",
            "timestamp": "2024-03-20T10:00:00"
          }
        ],
        "createdAt": "2024-02-20T08:45:00Z"
      },
      {
        "id": "F003",
        "name": "Palm Breeze Escape",
        "description": "Luxurious stay with a private palm grove, pool, and tropical vibes.",
        "normalPrice": 110.00,
        "holidayPrice": 160.00,
        "normalDeposit": 55.00,
        "holidayDeposit": 80.00,
        "area": 1300.00,
        "propertyType": "Farmhouse",
        "gatheringCapacity": 50,
        "sleepingCapacity": 20,
        "bathrooms": 4,
        "bedrooms": 5,
        "capacity": 30,
        "checkInTime": "12:00 PM",
        "checkOutTime": "10:00 AM",
       
        "securityDeposit": 200.00,
        "amenities": [
          "Swimming Pool",
          "Lawn",
          "WiFi",
          "Petting Zoo",
          "Mini Theater",
          "Snooker Table",
          "Rain Dance Area"
        ],
        "contact": {
          "phone": "+918888555222",
          "email": "contact@palmbreeze.com"
        },
        "address": {
          "street": "Bardoli Road, Kamrej",
          "city": "Surat",
          "state": "Gujarat",
          "country": "India",
          "zipCode": "395010"
        },
        "location": {
          "latitude": 21.2540,
          "longitude": 72.8811
        },
        "houseRules": {
          "couples": true,
          "pets": false,
          "nonVeg": true,
          "smoking": false,
          "decoration": false,
          "bachelors": true
        },
        "images": [
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0",
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0",
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0"
        ],
        "video": "https://drive.google.com/uc?id=palmbreeze-video",
        "status": "active",
        "averageRating": 4.5,
        "reviews": [
          {
            "name": "Ravi Patel",
            "rating": 5,
            "comment": "Amazing place to relax with friends!",
            "timestamp": "2024-04-10T14:32:00"
          },
          {
            "name": "Sneha Mehta",
            "rating": 4,
            "comment": "Great service and clean rooms. Pool was perfect.",
            "timestamp": "2024-03-20T10:00:00"
          }
        ],
        "createdAt": "2024-04-01T09:00:00Z"
      },
      {
        "id": "F004",
        "name": "Riverfront Bliss",
        "description": "Farmhouse with a beautiful river view and modern cottages.",
        "normalPrice": 130.00,
        "holidayPrice": 170.00,
        "normalDeposit": 65.00,
        "holidayDeposit": 85.00,
        "area": 1600.00,
        "propertyType": "Farmhouse",
        "gatheringCapacity": 55,
        "sleepingCapacity": 28,
        "bathrooms": 4,
        "bedrooms": 6,
        "capacity": 35,
        "checkInTime": "10:00 AM",
        "checkOutTime": "09:00 PM",
     
        "securityDeposit": 230.00,
        "amenities": [
          "Swimming Pool",
          "WiFi",
          "Boating",
          "Fishing Deck",
          "Cottage View"
        ],
        "contact": {
          "phone": "+919000000004",
          "email": "river@blissfarm.com"
        },
        "address": {
          "street": "River Road, Sachin",
          "city": "Surat",
          "state": "Gujarat",
          "country": "India",
          "zipCode": "395006"
        },
        "location": {
          "latitude": 21.1210,
          "longitude": 72.8365
        },
        "houseRules": {
          "couples": true,
          "pets": false,
          "nonVeg": true,
          "smoking": true,
          "decoration": true,
          "bachelors": false
        },
         "images": [
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0",
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0",
          "https://drive.usercontent.google.com/download?id=1oqnMH98-_in22ruDbEL2Rr-4sV2r6omM&export=view&authuser=0"
        ],
        "video": "https://drive.google.com/uc?id=riverfrontbliss-video",
        "status": "active",
        "averageRating": 4.5,
        "reviews": [
          {
            "name": "Ravi Patel",
            "rating": 5,
            "comment": "Amazing place to relax with friends!",
            "timestamp": "2024-04-10T14:32:00"
          },
          {
            "name": "Sneha Mehta",
            "rating": 4,
            "comment": "Great service and clean rooms. Pool was perfect.",
            "timestamp": "2024-03-20T10:00:00"
          }
        ],
        "createdAt": "2024-01-15T08:30:00Z"
      }
    ]
  }
  ''';

  // Getter for mock JSON data
  static String get mockJson => _mockJson;

  // Get all farms
  Future<List<Farm>> getFarms() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final Map<String, dynamic> response = json.decode(_mockJson);

    if (response['status'] == true) {
      final List<dynamic> data = response['data'];
      return data.map((json) => Farm.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load farms');
    }
  }

  // Get a single farm by ID
  Future<Farm> getFarmById(String id) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    final List<Farm> farms = await getFarms();
    final farm = farms.firstWhere((farm) => farm.id == id);
    return farm;
  }

  // Get farms by property type
  Future<List<Farm>> getFarmsByPropertyType(String propertyType) async {
    final List<Farm> farms = await getFarms();
    return farms.where((farm) => farm.propertyType == propertyType).toList();
  }

  // Get farms by city
  Future<List<Farm>> getFarmsByCity(String city) async {
    final List<Farm> farms = await getFarms();
    return farms
        .where((farm) => farm.address.city.toLowerCase() == city.toLowerCase())
        .toList();
  }

  // Get farms by price range
  Future<List<Farm>> getFarmsByPriceRange(
    double minPrice,
    double maxPrice,
  ) async {
    final List<Farm> farms = await getFarms();
    return farms
        .where(
          (farm) =>
              farm.normalOriginalPrice >= minPrice && farm.normalOriginalPrice <= maxPrice,
        )
        .toList();
  }

  // Get farms by rating
  Future<List<Farm>> getFarmsByRating(double minRating) async {
    final List<Farm> farms = await getFarms();
    return farms.where((farm) => farm.averageRating >= minRating).toList();
  }

  // Get farms by amenities
  Future<List<Farm>> getFarmsByAmenities(List<String> amenities) async {
    final List<Farm> farms = await getFarms();
    return farms.where((farm) {
      for (final amenity in amenities) {
        if (!farm.amenities.contains(amenity)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  // Search farms by keyword
  Future<List<Farm>> searchFarms(String keyword) async {
    final List<Farm> farms = await getFarms();
    final String searchTerm = keyword.toLowerCase();

    return farms.where((farm) {
      return farm.name.toLowerCase().contains(searchTerm) ||
          farm.description.toLowerCase().contains(searchTerm) ||
          farm.address.city.toLowerCase().contains(searchTerm) ||
          farm.address.state.toLowerCase().contains(searchTerm) ||
          farm.propertyType.toLowerCase().contains(searchTerm);
    }).toList();
  }
}

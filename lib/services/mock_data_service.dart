import 'dart:convert';
import '../models/booking.dart';

class MockDataService {
  static final MockDataService _instance = MockDataService._internal();
  
  factory MockDataService() {
    return _instance;
  }
  
  MockDataService._internal();
  
  List<Booking> _bookings = [];
  
  Future<List<Booking>> getBookings() async {
    if (_bookings.isEmpty) {
      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Get today's date
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todayStr = today.toIso8601String().split('T')[0];
      final todayStrPlus1 = today.add(const Duration(days: 1)).toIso8601String().split('T')[0];
      final todayStrPlus2 = today.add(const Duration(days: 2)).toIso8601String().split('T')[0];
      final todayStrPlus3 = today.add(const Duration(days: 3)).toIso8601String().split('T')[0];
      
      // Mock API response
      final String jsonString = '''
      {
        "farm_bookings": [
          {
            "id": "B1001",
            "booking_datetime": "${todayStr}T10:30:00",
            "checkin_datetime": "${todayStr}T13:00:00",
            "checkout_datetime": "${todayStr}T11:00:00",
            "status": "confirmed",
            "type": "booking confirmed, deposit received",
            "farm": {
              "name": "Palm Paradise",
              "owner_name": "Ravi Kumar",
              "owner_phone": "+919123456789",
              "owner_email": "ravi@palmparadise.com",
              "location": {
                "address": "Alibaug, Maharashtra",
                "city": "Alibaug",
                "state": "Maharashtra",
                "latitude": 18.6483,
                "longitude": 72.8741
              },
              "property_type": "Farmhouse",
              "area": 3.0,
              "images": [
                "https://drive.google.com/uc?export=view&id=1IMGCONFIRM1",
                "https://drive.google.com/uc?export=view&id=1IMGCONFIRM2"
              ],
              "videos": [
                "https://drive.google.com/uc?export=view&id=1VIDCONFIRM1"
              ]
            },
            "client": {
              "name": "Nikhil Thakur",
              "phone": "+917799885522",
              "email": "nikhil@example.com",
              "address": "Chembur, Mumbai"
            },
            "guests": 7,
            "payment": {
              "total_amount": 12000,
              "advance_paid": 4000,
              "pending_amount": 8000
            },
            "farm_images": [
              "https://drive.google.com/uc?export=view&id=1IMGCONFIRM1",
              "https://drive.google.com/uc?export=view&id=1IMGCONFIRM2"
            ],
            "farm_video": "https://drive.google.com/uc?export=view&id=1VIDCONFIRM1",
            "notes": "Guest requested early check-in if possible"
          },
          {
            "id": "B1002",
            "booking_datetime": "${todayStr}T09:00:00",
            "checkin_datetime": "${todayStr}T10:00:00",
            "checkout_datetime": "${todayStr}T12:00:00",
            "status": "completed",
            "type": "booking completed, full payment done",
            "farm": {
              "name": "Hilltop Haven",
              "owner_name": "Priya Sharma",
              "owner_phone": "+919887766554",
              "owner_email": "priya@hilltophaven.com",
              "location": {
                "address": "Mahabaleshwar, Satara",
                "city": "Mahabaleshwar",
                "state": "Maharashtra",
                "latitude": 17.9230,
                "longitude": 73.6586
              },
              "property_type": "Villa",
              "area": 4.0,
              "images": [
                "https://drive.google.com/uc?export=view&id=1IMGCOMPLETE1"
              ],
              "videos": []
            },
            "client": {
              "name": "Kavita Nair",
              "phone": "+917812345678",
              "email": "kavita@example.com",
              "address": "Vashi, Navi Mumbai"
            },
            "guests": 4,
            "payment": {
              "total_amount": 10000,
              "advance_paid": 5000,
              "pending_amount": 0
            },
            "farm_images": [
              "https://drive.google.com/uc?export=view&id=1IMGCOMPLETE1"
            ],
            "farm_video": null,
            "notes": null
          },
          {
            "id": "B1003",
            "booking_datetime": "2023-04-14T12:30:00",
            "checkin_datetime": "2023-04-20T14:00:00",
            "checkout_datetime": "2023-04-21T10:00:00",
            "status": "cancelled",
            "type": "booking confirmed and deposit received but cancelled by client",
            "farm": {
              "name": "River Breeze",
              "owner_name": "Alok Mehta",
              "owner_phone": "+918888666444",
              "owner_email": "alok@riverbreeze.com",
              "location": {
                "address": "Kolad, Maharashtra",
                "city": "Kolad",
                "state": "Maharashtra",
                "latitude": 18.3300,
                "longitude": 73.2100
              },
              "property_type": "Cottage",
              "area": 2.5,
              "images": [
                "https://drive.google.com/uc?export=view&id=1IMGCANCEL1"
              ],
              "videos": []
            },
            "client": {
              "name": "Shweta Bansal",
              "phone": "+918899776655",
              "email": "shweta@example.com",
              "address": "Kharghar, Navi Mumbai"
            },
            "guests": 5,
            "payment": {
              "total_amount": 9000,
              "advance_paid": 3000,
              "pending_amount": 0
            },
            "farm_images": [
              "https://drive.google.com/uc?export=view&id=1IMGCANCEL1"
            ],
            "farm_video": null,
            "notes": "Cancelled due to emergency"
          },
          {
            "id": "B1004",
            "booking_datetime": "2023-04-17T16:00:00",
            "checkin_datetime": "2023-04-19T13:00:00",
            "checkout_datetime": "2023-04-20T11:00:00",
            "status": "confirmed",
            "type": "booking confirmed, deposit received",
            "farm": {
              "name": "Golden Acres",
              "owner_name": "Meena Joshi",
              "owner_phone": "+919733221100",
              "owner_email": "meena@goldenacres.com",
              "location": {
                "address": "Mulshi, Pune",
                "city": "Mulshi",
                "state": "Maharashtra",
                "latitude": 18.5700,
                "longitude": 73.4800
              },
              "property_type": "Farmhouse",
              "area": 3.5,
              "images": [
                "https://drive.google.com/uc?export=view&id=1IMGUPCOMING1"
              ],
              "videos": [
                "https://drive.google.com/uc?export=view&id=1VIDUPCOMING1"
              ]
            },
            "client": {
              "name": "Aditya Deshmukh",
              "phone": "+919812349876",
              "email": "aditya@example.com",
              "address": "Shivaji Nagar, Pune"
            },
            "guests": 6,
            "payment": {
              "total_amount": 9500,
              "advance_paid": 3500,
              "pending_amount": 6000
            },
            "farm_images": [
              "https://drive.google.com/uc?export=view&id=1IMGUPCOMING1"
            ],
            "farm_video": "https://drive.google.com/uc?export=view&id=1VIDUPCOMING1",
            "notes": "Guest requested late check-out"
          },
          {
            "id": "B1005",
            "booking_datetime": "${todayStr}T15:45:00",
            "checkin_datetime": "${todayStrPlus2}T13:00:00",
            "checkout_datetime": "${todayStrPlus3}T11:00:00",
            "status": "confirmed",
            "type": "booking confirmed, deposit received",
            "farm": {
              "name": "Nature's Nest",
              "owner_name": "Harshita Rao",
              "owner_phone": "+919999123456",
              "owner_email": "harshita@naturesnest.com",
              "location": {
                "address": "Karjat, Maharashtra",
                "city": "Karjat",
                "state": "Maharashtra",
                "latitude": 18.9100,
                "longitude": 73.3200
              },
              "property_type": "Cottage",
              "area": 2.0,
              "images": [
                "https://drive.google.com/uc?export=view&id=1IMGUPCOMING2"
              ],
              "videos": []
            },
            "client": {
              "name": "Rohit Shetty",
              "phone": "+917000112233",
              "email": "rohit@example.com",
              "address": "Andheri, Mumbai"
            },
            "guests": 3,
            "payment": {
              "total_amount": 8000,
              "advance_paid": 2000,
              "pending_amount": 6000
            },
            "farm_images": [
              "https://drive.google.com/uc?export=view&id=1IMGUPCOMING2"
            ],
            "farm_video": null,
            "notes": "Need parking facility confirmation"
          },
          {
            "id": "B1006",
            "booking_datetime": "${todayStr}T11:00:00",
            "checkin_datetime": "${todayStrPlus1}T12:00:00",
            "checkout_datetime": "${todayStrPlus2}T10:00:00",
            "status": "confirmed",
            "type": "booking confirmed, deposit received",
            "farm": {
              "name": "Greenview Estate",
              "owner_name": "Ritika Shah",
              "owner_phone": "+918888555444",
              "owner_email": "ritika@greenview.com",
              "location": {
                "address": "Lonavala, Maharashtra",
                "city": "Lonavala",
                "state": "Maharashtra",
                "latitude": 18.7550,
                "longitude": 73.4070
              },
              "property_type": "Villa",
              "area": 4.5,
              "images": [
                "https://drive.google.com/uc?export=view&id=1IMGUPCOMING3"
              ],
              "videos": [
                "https://drive.google.com/uc?export=view&id=1VIDUPCOMING2"
              ]
            },
            "client": {
              "name": "Deepika Salunke",
              "phone": "+919988776655",
              "email": "deepika@example.com",
              "address": "Kalyani Nagar, Pune"
            },
            "guests": 8,
            "payment": {
              "total_amount": 15000,
              "advance_paid": 5000,
              "pending_amount": 10000
            },
            "farm_images": [
              "https://drive.google.com/uc?export=view&id=1IMGUPCOMING3"
            ],
            "farm_video": "https://drive.google.com/uc?export=view&id=1VIDUPCOMING2",
            "notes": "Requested swimming pool access confirmation"
          }
        ]
      }
      ''';
      
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> bookingsJson = jsonData['farm_bookings'];
      
      _bookings = bookingsJson.map((json) => Booking.fromJson(json)).toList();
    }
    
    return _bookings;
  }
  
  Future<List<Booking>> getTodayBookings() async {
    final allBookings = await getBookings();
    return allBookings.where((booking) => booking.isToday()).toList();
  }
  
  Future<List<Booking>> getTodayCheckins() async {
    final allBookings = await getBookings();
    return allBookings.where((booking) => booking.isCheckInToday()).toList();
  }
  
  Future<List<Booking>> getUpcomingBookings() async {
    final allBookings = await getBookings();
    return allBookings.where((booking) => booking.isUpcoming()).toList();
  }
  
  Future<List<Booking>> getPastBookings() async {
    final allBookings = await getBookings();
    return allBookings.where((booking) => booking.isPast()).toList();
  }
  
  Future<List<Booking>> getCancelledBookings() async {
    final allBookings = await getBookings();
    return allBookings.where((booking) => booking.isCancelled()).toList();
  }
  
  Future<Booking?> getBookingById(String bookingId) async {
    final allBookings = await getBookings();
    try {
      return allBookings.firstWhere((booking) => booking.id == bookingId);
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> createBooking({
    required String farmId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
    required String guestName,
    required String guestEmail,
    required String guestPhone,
    required int numberOfGuests,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 1));

    // Generate a unique booking ID
    final bookingId = 'BK${DateTime.now().millisecondsSinceEpoch}';

    // Create a new booking
    final booking = {
      'id': bookingId,
      'booking_datetime': DateTime.now().toIso8601String(),
      'checkin_datetime': checkInDate.toIso8601String(),
      'checkout_datetime': checkOutDate.toIso8601String(),
      'status': 'pending',
      'farm': {
        'id': farmId,
        // Add other farm details as needed
      },
      'client': {
        'name': guestName,
        'email': guestEmail,
        'phone': guestPhone,
      },
      'number_of_guests': numberOfGuests,
      'payment': {
        'status': 'pending',
        'amount': 0.0, // This will be calculated on the server
      },
    };

    return booking;
  }
} 
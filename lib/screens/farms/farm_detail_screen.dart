import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import '../../models/farm.dart';
import '../../utils/dio_client.dart';
import '../../utils/constants.dart';
import '../../providers/farm_provider.dart';
import 'dart:developer';

class FarmDetailScreen extends StatefulWidget {
  final String farmId;

  const FarmDetailScreen({super.key, required this.farmId});

  @override
  State<FarmDetailScreen> createState() => _FarmDetailScreenState();
}

class _FarmDetailScreenState extends State<FarmDetailScreen> {
  Map<String, dynamic>? _farmData;
  bool _isLoading = true;
  int _currentImageIndex = 0;
  VideoPlayerController? _videoController;
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  ScrollController _scrollController = ScrollController();
  bool _isCollapsed = false;
  Color _titleColor = Colors.white;
  late Farm farm;

  @override
  void initState() {
    super.initState();
    _fetchFarmDetails();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      if (_scrollController.offset > (300 - kToolbarHeight)) {
        if (!_isCollapsed) {
          setState(() {
            _isCollapsed = true;
          });
        }
      } else {
        if (_isCollapsed) {
          setState(() {
            _isCollapsed = false;
          });
        }
      }
    }
  }

  Future<void> _fetchFarmDetails() async {
    try {
      setState(() => _isLoading = true);

      final Response<dynamic> response = await DioClient.instance.get(
        '${ApiConfig.FARMS_ENDPOINT}/${widget.farmId}',
        options: Options(
          headers: {
            'Authorization':
                'Bearer ${DioClient.instance.options.headers['Authorization']?.toString().split(' ').last}',
          },
        ),
      );

      log('Farm Details API Response: ${response.data}');

      if (response.statusCode == 200 && response.data['success'] == true) {
        setState(() {
          _farmData = response.data['data'];
          _isLoading = false;
        });

        if (_farmData?['video'] != null && _farmData!['video'].isNotEmpty) {
          await _initializeVideo(_farmData!['video']);
        }
      } else {
        throw Exception(
          'Failed to fetch farm details: ${response.statusMessage}',
        );
      }
    } catch (e) {
      log('Error fetching farm details: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading farm details: $e')),
        );
      }
    }
  }

  Future<void> _initializeVideo(String videoUrl) async {
    _videoController = VideoPlayerController.network(videoUrl);
    try {
      await _videoController!.initialize();
      setState(() {});
    } catch (e) {
      log('Error initializing video: $e');
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _mapController?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _getGoogleDriveImageUrl(String url) {
    final RegExp regExp = RegExp(r'[-\w]{25,}');
    final RegExpMatch? match = regExp.firstMatch(url);
    if (match != null) {
      final String? fileId = match.group(0);
      return 'https://drive.google.com/uc?id=$fileId';
    }
    return url;
  }

  Future<void> _sharePdf() async {
    try {
      // Log farm data
      print("FarmData: $_farmData");
      if (_farmData == null) {
        debugPrint('❌ Farm data is not loaded yet.');
        return;
      }

      // Parse farm data
      final Farm farm = Farm.fromJson(_farmData!);
      print("Parsed Farm: ${farm.toJson()}");

      // Generate PDF
      final Uint8List pdfBytes = await generateFarmPdf(farm);

      // Write PDF to temporary directory
      final Directory output = await getTemporaryDirectory();
      final File file = File("${output.path}/farm_details.pdf");
      await file.writeAsBytes(pdfBytes);

      // Ensure file exists and log size
      if (await file.exists()) {
        final int size = await file.length();
        debugPrint("✅ PDF written successfully, size: $size bytes");
      } else {
        debugPrint("❌ PDF file does not exist after writing.");
        return;
      }

      // Share the PDF
      await Share.shareXFiles([
        XFile(file.path),
      ], subject: 'Farm Details - ${farm.name}');
      debugPrint("✅ PDF shared successfully.");
    } catch (e, stackTrace) {
      // Log the error and stack trace for debugging
      debugPrint('❌ Error sharing PDF: $e');
      debugPrint('StackTrace: $stackTrace');
    }
  }

  Future<Uint8List> generateFarmPdf(Farm farm) async {
    final pw.Document pdf = pw.Document();

    final pw.Font notoRegular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'),
    );

    pw.MemoryImage? farmImage;

    try {
      if (farm.images.isNotEmpty) {
        final String imageUrl = farm.images[0];

        // Extract and build direct Google Drive link
        final RegExp regExp = RegExp(r'(?:/d/|id=)([a-zA-Z0-9_-]{25,})');
        final RegExpMatch? match = regExp.firstMatch(imageUrl);
        final String? driveId = match?.group(1);
        final String finalImageUrl =
            driveId != null
                ? 'https://drive.google.com/uc?export=view&id=$driveId'
                : imageUrl;

        final http.Response response = await http.get(
          Uri.parse(finalImageUrl),
          headers: {
            'User-Agent': 'Mozilla/5.0',
            'Accept': 'image/*',
            'Referer': 'https://drive.google.com/',
          },
        );

        final String contentType = response.headers['content-type'] ?? '';
        if (response.statusCode == 200 &&
            response.bodyBytes.isNotEmpty &&
            contentType.contains('image/') &&
            response.bodyBytes.lengthInBytes < 5 * 1024 * 1024) {
          farmImage = pw.MemoryImage(response.bodyBytes);
        } else {
          debugPrint("⚠️ Skipping image: Invalid or unsupported.");
        }
      }
    } catch (e) {
      debugPrint('Error loading farm image: $e');
    }

    final pw.MemoryImage iconImage = pw.MemoryImage(
      (await rootBundle.load(
        'assets/icons/ic_location.png',
      )).buffer.asUint8List(),
    );

    final pw.MemoryImage starImage = pw.MemoryImage(
      (await rootBundle.load('assets/icons/ic_star.png')).buffer.asUint8List(),
    );

    // Helper
    pw.Widget _buildCard({
      required String title,
      required List<Map<String, String>> rows,
    }) {
      return pw.Container(
        width: double.infinity,
        // Ensure full width
        margin: const pw.EdgeInsets.only(bottom: 15),
        padding: const pw.EdgeInsets.all(15),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey200,
          borderRadius: pw.BorderRadius.circular(12),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 16,
                font: notoRegular,
                color: PdfColors.green,
              ),
            ),
            pw.SizedBox(height: 10),
            ...rows.map((Map<String, String> row) {
              final String key = row.keys.first;
              final String value = row.values.first;

              // If key is empty, only display the value
              if (key.isEmpty) {
                return pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 6),
                  child: pw.Text(
                    value,
                    style: pw.TextStyle(font: notoRegular, fontSize: 12),
                  ),
                );
              } else {
                return pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 6),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Text(
                          '$key:',
                          style: pw.TextStyle(font: notoRegular, fontSize: 12),
                        ),
                      ),
                      pw.Expanded(
                        flex: 6,
                        child: pw.Text(
                          value,
                          style: pw.TextStyle(font: notoRegular, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                );
              }
            }).toList(),
          ],
        ),
      );
    }

    // Start building PDF
    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(20),
        build:
            (pw.Context context) => [
              pw.Center(
                child: pw.Text(
                  'BOOK MY FARM',
                  style: pw.TextStyle(
                    fontSize: 24,
                    font: notoRegular,
                    color: PdfColors.green800,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Farm Details:',
                style: pw.TextStyle(
                  fontSize: 24,
                  font: notoRegular,
                  color: PdfColors.green,
                ),
              ),
              pw.SizedBox(height: 20),

              if (farmImage != null)
                pw.Container(
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    borderRadius: pw.BorderRadius.circular(12),
                    color: PdfColors.grey100,
                  ),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.ClipRRect(
                        horizontalRadius: 12,
                        verticalRadius: 12,
                        child: pw.Image(
                          farmImage,
                          width: 220,
                          height: 140,
                          fit: pw.BoxFit.cover,
                        ),
                      ),
                      pw.SizedBox(width: 15),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceBetween,
                              children: [
                                pw.Text(
                                  farm.name,
                                  style: pw.TextStyle(
                                    fontSize: 18,
                                    font: notoRegular,
                                  ),
                                ),
                                pw.Row(
                                  children: [
                                    pw.Image(starImage, width: 18, height: 18),
                                    pw.SizedBox(width: 5),
                                    pw.Text(
                                      farm.averageRating.toString(),
                                      style: pw.TextStyle(
                                        font: notoRegular,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            pw.SizedBox(height: 10),
                            pw.Text(
                              'Type: ${farm.propertyType}',
                              style: pw.TextStyle(font: notoRegular),
                            ),
                            pw.SizedBox(height: 8),
                            pw.Text(
                              'Description: ${farm.description ?? 'Not available'}',
                              style: pw.TextStyle(font: notoRegular),
                            ),
                            pw.SizedBox(height: 8),
                            pw.Text(
                              'Address: ${farm.address.street}, ${farm.address.city}, ${farm.address.state}',
                              style: pw.TextStyle(
                                font: notoRegular,
                                fontSize: 12,
                              ),
                            ),
                            pw.SizedBox(height: 6),
                            pw.UrlLink(
                              destination:
                                  'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent("${farm.address.street}, ${farm.address.city}, ${farm.address.state}")}',
                              child: pw.Row(
                                children: [
                                  pw.Image(iconImage, width: 15, height: 15),
                                  pw.SizedBox(width: 5),
                                  pw.Text(
                                    'Tap here to open in Google Maps',
                                    style: pw.TextStyle(
                                      font: notoRegular,
                                      fontSize: 14,
                                      color: PdfColors.green,
                                      decoration: pw.TextDecoration.underline,
                                    ),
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

              pw.SizedBox(height: 25),

              _buildCard(
                title: 'Farm Information',
                rows: [
                  {'Area': '${farm.area} sq ft'},
                  {'Check-in Time': farm.checkInTime ?? 'Not available'},
                  {'Check-out Time': farm.checkOutTime ?? 'Not available'},
                  {'Capacity': '${farm.capacity} people'},
                  {'Bedrooms': '${farm.bedrooms}'},
                  {'AC Bedrooms': '${farm.acBedroom}'},
                ],
              ),

              _buildCard(
                title: 'Payment Details',
                rows: [
                  {'Normal Original Price': '₹${farm.normalOriginalPrice}'},
                  {'Normal Discounted Price': '₹${farm.normalDiscountedPrice}'},
                  {'Normal Deposit': '₹${farm.normalDeposit}'},
                  {'Holiday Original Price': '₹${farm.holidayOriginalPrice}'},
                  {
                    'Holiday Discounted Price':
                        '₹${farm.holidayDiscountedPrice}',
                  },
                  {'Holiday Deposit': '₹${farm.holidayDeposit}'},
                ],
              ),
              if (farm.amenities.isNotEmpty)
                _buildCard(
                  title: 'Amenities',
                  rows: farm.amenities.map((a) => {'': a}).toList(),
                ),
              if (farm.houseRules != null)
                _buildCard(
                  title: 'House Rules',
                  rows: [
                    {'Couples Only': farm.houseRules.couples ? 'Yes' : 'No'},
                    {'Pets Allowed': farm.houseRules.pets ? 'Yes' : 'No'},
                    {'Smoking Allowed': farm.houseRules.smoking ? 'Yes' : 'No'},
                    {'Non-Veg Allowed': farm.houseRules.nonVeg ? 'Yes' : 'No'},
                    {
                      'Decoration Allowed':
                          farm.houseRules.decoration ? 'Yes' : 'No',
                    },
                    {
                      'Bachelors Allowed':
                          farm.houseRules.bachelors ? 'Yes' : 'No',
                    },
                  ],
                ),
              pw.SizedBox(height: 30),
              pw.Center(
                child: pw.Text(
                  'Thank you for choosing Book My Farm!',
                  style: pw.TextStyle(
                    font: notoRegular,
                    fontSize: 14,
                    color: PdfColors.green,
                  ),
                ),
              ),
            ],
      ),
    );

    return pdf.save();
  }

  Future<void> _openGoogleMaps() async {
    if (_farmData == null) return;

    final String googleMapsUrl =
        'https://www.google.com/maps/dir/?api=1&destination=${_farmData!['location']['latitude']},${_farmData!['location']['longitude']}';
    final Uri uri = Uri.parse(googleMapsUrl);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps')),
        );
      }
    }
  }

  Future<void> _toggleFarmStatus() async {
    if (_farmData == null) return;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder:
          (BuildContext context) => AlertDialog(
            title: Text(
              '${_farmData!['status'] == 'active' ? 'Deactivate' : 'Activate'} Farm',
            ),
            content: Text(
              'Are you sure you want to ${_farmData!['status'] == 'active' ? 'deactivate' : 'activate'} this farm?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  _farmData!['status'] == 'active' ? 'Deactivate' : 'Activate',
                ),
              ),
            ],
          ),
    );

    if (confirm == true) {
      try {
        final FarmProvider farmProvider = Provider.of<FarmProvider>(
          context,
          listen: false,
        );

        if (_farmData!['status'] == 'active') {
          await farmProvider.deactivateFarm(widget.farmId);

          setState(() {
            _farmData!['status'] = 'inactive';
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Farm deactivated successfully'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          await farmProvider.activateFarm(widget.farmId);

          setState(() {
            _farmData!['status'] = 'active';
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Farm activated successfully'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      } catch (e) {
        log('Error toggling farm status: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating farm status: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_farmData == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Farm not found')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            floating: false,
            pinned: true,
            centerTitle: false,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding:
                  _isCollapsed
                      ? const EdgeInsets.only(left: 56, bottom: 16)
                      : const EdgeInsets.only(left: 16, bottom: 16),
              title: Text(
                _farmData!['name'],
                style: TextStyle(
                  color: _titleColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  shadows: [
                    Shadow(
                      offset: const Offset(0, 1),
                      blurRadius: 3.0,
                      color: Colors.black.withOpacity(
                        _titleColor == Colors.white ? 1.0 : 0.0,
                      ),
                    ),
                  ],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  FlutterCarousel(
                    options: CarouselOptions(
                      height: 350.0,
                      viewportFraction: 1.0,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 4),
                      autoPlayAnimationDuration: const Duration(
                        milliseconds: 1200,
                      ),
                      autoPlayCurve: Curves.easeInOut,
                      onPageChanged: (
                        int index,
                        CarouselPageChangedReason reason,
                      ) {
                        setState(() {
                          _currentImageIndex = index;
                        });
                      },
                      showIndicator: false,
                    ),
                    items:
                        List<String>.from(_farmData!['images']).map((
                          String imageUrl,
                        ) {
                          return Builder(
                            builder: (BuildContext context) {
                              return Image.network(
                                _getGoogleDriveImageUrl(imageUrl),
                                fit: BoxFit.cover,
                                errorBuilder: (
                                  BuildContext context,
                                  Object error,
                                  StackTrace? stackTrace,
                                ) {
                                  return Container(
                                    color: Colors.grey[300],
                                    child: const Center(
                                      child: Icon(
                                        Icons.image_not_supported,
                                        size: 60,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        }).toList(),
                  ),
                  // Gradient overlay to darken the image for better title visibility
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.8), // Darker overlay
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10.0,
                    // Increased bottom value to move indicator further down
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children:
                          List<String>.from(
                            _farmData!['images'],
                          ).asMap().entries.map((entry) {
                            return Container(
                              width: 10.0,
                              height: 10.0,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 5.0,
                              ),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(
                                  _currentImageIndex == entry.key ? 0.9 : 0.5,
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.share,
                  color: _titleColor, // White icon for contrast
                  size: 28,
                ),
                onPressed: _sharePdf,
                tooltip: 'Share Farm',
                splashColor: Colors.blue.withOpacity(
                  0.2,
                ), // Subtle splash effect
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  _buildDescription(),
                  const SizedBox(height: 16),
                  _buildPricing(),
                  const SizedBox(height: 16),
                  _buildCapacity(),
                  const SizedBox(height: 16),
                  _buildTiming(),
                  const SizedBox(height: 16),
                  _buildAmenities(),
                  const SizedBox(height: 16),
                  _buildLocation(),
                  const SizedBox(height: 16),
                  _buildHouseRules(),
                  const SizedBox(height: 16),
                  _buildOwnerContact(),
                  const SizedBox(height: 16),
                  _buildStatusToggle(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color:
                    _farmData!['status'] == 'active'
                        ? Colors.green
                        : Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _farmData!['status'] == 'active' ? 'Active' : 'Inactive',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                Text(
                  _farmData!['averageRating'].toString(),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${_farmData!['address']['city'] ?? ""}, ${_farmData!['address']['state'] ?? ""}',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.black54),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About this place',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          _farmData!['description'],
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.black87),
        ),
      ],
    );
  }

  Widget _buildPricing() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pricing',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildPricingRow(
                  'Normal Days (Original)',
                  _farmData!['normalOriginalPrice'].toDouble(),
                ),
                const Divider(),
                _buildPricingRow(
                  'Normal Days Discount',
                  _farmData!['normalDiscountPercent'].toDouble(),
                  isDiscount: true,
                ),
                const Divider(),
                _buildPricingRow(
                  'Normal Days (Discounted)',
                  _farmData!['normalDiscountedPrice'].toDouble(),
                  isDiscounted: true,
                ),
                const Divider(),
                _buildPricingRow(
                  'Holiday (Original)',
                  _farmData!['holidayOriginalPrice'].toDouble(),
                ),
                const Divider(),
                _buildPricingRow(
                  'Holiday Discount',
                  _farmData!['holidayDiscountPercent'].toDouble(),
                  isDiscount: true,
                ),
                const Divider(),
                _buildPricingRow(
                  'Holiday (Discounted)',
                  _farmData!['holidayDiscountedPrice'].toDouble(),
                  isDiscounted: true,
                ),
                const Divider(),
                _buildPricingRow(
                  'Normal Deposit',
                  _farmData!['normalDeposit'].toDouble(),
                ),
                const Divider(),
                _buildPricingRow(
                  'Holiday Deposit',
                  _farmData!['holidayDeposit'].toDouble(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPricingRow(
    String label,
    double amount, {
    bool isDiscount = false,
    bool isDiscounted = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.black87,
              fontWeight: isDiscounted ? FontWeight.bold : null,
            ),
          ),
          Text(
            isDiscount
                ? '${amount.toStringAsFixed(1)}%'
                : '₹${amount.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color:
                  isDiscounted
                      ? Theme.of(context).colorScheme.primary
                      : isDiscount
                      ? Colors.orange
                      : Theme.of(context).colorScheme.onSurface,
              fontWeight: isDiscounted ? FontWeight.bold : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapacity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Capacity',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildCapacityRow(
                  'Area',
                  '${_farmData!['area']} sq ft',
                  Icons.area_chart,
                ),
                const Divider(),
                _buildCapacityRow(
                  'Bedrooms',
                  '${_farmData!['bedrooms']} rooms',
                  Icons.bedroom_parent,
                ),  const Divider(),
                _buildCapacityRow(
                  'Ac Bedrooms',
                  '${_farmData!['acBedroom']} rooms',
                  Icons.bedroom_parent,
                ),
                const Divider(),
                _buildCapacityRow(
                  'Total Capacity',
                  '${_farmData!['capacity']} people',
                  Icons.people,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCapacityRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          const SizedBox(width: 16),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTiming() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Timing',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildTimingRow(
                  'Check-in Time',
                  _farmData!['checkInTime'],
                  Icons.login,
                ),
                const Divider(),
                _buildTimingRow(
                  'Check-out Time',
                  _farmData!['checkOutTime'],
                  Icons.logout,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimingRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          const SizedBox(width: 16),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenities() {
    final List<dynamic> amenities = _farmData!['amenities'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Amenities',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children:
              amenities.map<Widget>((dynamic amenity) {
                return Chip(
                  label: Text(amenity.toString()),
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildLocation() {
    final LatLng location = LatLng(
      _farmData!['location']['latitude'].toDouble(),
      _farmData!['location']['longitude'].toDouble(),
    );

    _markers = {
      Marker(
        markerId: MarkerId(_farmData!['id']),
        position: location,
        infoWindow: InfoWindow(
          title: _farmData!['name'],
          snippet:
              '${_farmData!['address']['street']}, ${_farmData!['address']['city']}',
        ),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Location',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_farmData!['address']['street']}, ${_farmData!['address']['city']}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Text(
                      '${_farmData!['address']['state']}, ${_farmData!['address']['country']} - ${_farmData!['address']['zipCode']}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 200,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(12),
                  ),
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: location,
                      zoom: 15,
                    ),
                    markers: _markers,
                    onMapCreated: (GoogleMapController controller) {
                      _mapController = controller;
                    },
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    zoomControlsEnabled: true,
                    mapToolbarEnabled: false,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _openGoogleMaps,
                    icon: const Icon(Icons.directions),
                    label: const Text('Get Directions'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHouseRules() {
    final dynamic rules = _farmData!['houseRules'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'House Rules',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildRuleRow('Couples Allowed', rules['couples']),
                _buildRuleRow('Pets Allowed', rules['pets']),
                _buildRuleRow('Non-Veg Allowed', rules['nonVeg']),
                _buildRuleRow('Smoking Allowed', rules['smoking']),
                _buildRuleRow('Decoration Allowed', rules['decoration']),
                _buildRuleRow('Bachelors Allowed', rules['bachelors']),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRuleRow(String label, bool allowed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          Icon(
            allowed ? Icons.check_circle : Icons.cancel,
            color: allowed ? Colors.green : Colors.red,
            size: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusToggle() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Farm Status',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Current Status:',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color:
                        _farmData!['status'] == 'active'
                            ? Colors.green
                            : Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _farmData!['status'] == 'active' ? 'Active' : 'Inactive',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _toggleFarmStatus,
                icon: Icon(
                  _farmData!['status'] == 'active'
                      ? Icons.block
                      : Icons.check_circle,
                ),
                label: Text(
                  _farmData!['status'] == 'active'
                      ? 'Deactivate Farm'
                      : 'Activate Farm',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _farmData!['status'] == 'active'
                          ? Colors.red
                          : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOwnerContact() {
    final bool hasOwnerContact =
        _farmData!['ownerPhone'] != null || _farmData!['ownerEmail'] != null;

    if (!hasOwnerContact) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Owner Contact',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_farmData!['ownerPhone'] != null) ...[
              Row(
                children: [
                  Icon(
                    Icons.phone,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _farmData!['ownerPhone'],
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            if (_farmData!['ownerEmail'] != null) ...[
              Row(
                children: [
                  Icon(
                    Icons.email,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _farmData!['ownerEmail'],
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

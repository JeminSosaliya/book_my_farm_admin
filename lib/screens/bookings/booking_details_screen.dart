import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pdf/pdf.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import '../../utils/image_utils.dart';
import '../../models/booking.dart';
import 'package:http/http.dart' as http;

class BookingDetailsScreen extends StatefulWidget {
  final Booking booking;

  const BookingDetailsScreen({Key? key, required this.booking})
    : super(key: key);

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  late GoogleMapController _mapController;
  final Set<Marker> _markers = {};
  bool _isLoading = true;
  VideoPlayerController? _videoController;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeMap();
    _initializeVideo();
  }

  Future<void> _initializeMap() async {
    final LatLng farmLocation = LatLng(
      widget.booking.farm.location.latitude,
      widget.booking.farm.location.longitude,
    );

    setState(() {
      _markers.add(
        Marker(
          markerId: const MarkerId('farm_location'),
          position: farmLocation,
          infoWindow: InfoWindow(title: widget.booking.farm.name),
        ),
      );
      _isLoading = false;
    });
  }

  Future<void> _initializeVideo() async {
    if (widget.booking.farmVideo != null &&
        widget.booking.farmVideo!.isNotEmpty) {
      _videoController = VideoPlayerController.network(
        widget.booking.farmVideo!,
      );
      await _videoController!.initialize();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _launchDirections() async {
    final LatLng farmLocation = LatLng(
      widget.booking.farm.location.latitude,
      widget.booking.farm.location.longitude,
    );

    final url =
        'https://www.google.com/maps/dir/?api=1&destination=${farmLocation.latitude},${farmLocation.longitude}';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch directions')),
        );
      }
    }
  }

  Future<void> _shareBookingDetails() async {
    final pdf = await _generatePdf();
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/booking_details.pdf');
    await file.writeAsBytes(pdf);

    await Share.shareXFiles([
      XFile(file.path),
    ], subject: 'Booking Details - ${widget.booking.farm.name}');
  }

  Future<void> _downloadPdf() async {
    final pdf = await _generatePdf();
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/booking_details.pdf');
    await file.writeAsBytes(pdf);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('PDF saved to ${file.path}')));
    }
  }

  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();
    final customFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'),
    );


    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');

    // Try to download and cache the first image
    String getDirectGoogleDriveImageUrl(String fileId) {
      return 'https://drive.google.com/uc?export=view&id=$fileId';
    }

    String? extractGoogleDriveImageId(String url) {
      final driveIdMatch = RegExp(r'/d/([a-zA-Z0-9-_]+)').firstMatch(url);
      if (driveIdMatch != null) {
        return driveIdMatch.group(1);
      }
      return null;
    }

    pw.MemoryImage? farmImage;
    try {
      if (widget.booking.farm.images.isNotEmpty) {
        final imageUrl = widget.booking.farm.images[0];
        final driveId = extractGoogleDriveImageId(imageUrl);
        final finalImageUrl =
            driveId != null ? getDirectGoogleDriveImageUrl(driveId) : imageUrl;

        final headers = {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
          'Accept': 'image/jpeg,image/png,image/*,*/*;q=0.8',
          'Accept-Encoding': 'gzip, deflate, br',
          'Referer': 'https://drive.google.com/',
        };

        final response = await http.get(
          Uri.parse(finalImageUrl),
          headers: headers,
        );

        if (response.statusCode == 200) {
          final contentType = response.headers['content-type'];
          if (contentType != null &&
              (contentType.contains('image/') ||
                  contentType.contains('application/octet-stream'))) {
            farmImage = pw.MemoryImage(response.bodyBytes);
          }
        }
      }
    } catch (e) {
      print('Error loading farm image: $e');
    }

    // Helper function to build the info cards with enhanced design
    pw.Widget _buildCard({
      required String title,
      required List<Map<String, String>> rows,
    }) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 15),
        padding: const pw.EdgeInsets.all(15),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey200,
          borderRadius: pw.BorderRadius.circular(12),
          boxShadow: [
            pw.BoxShadow(
              color: PdfColor.fromInt(0x1A000000),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.green,
                font: customFont,
              ),
            ),
            pw.SizedBox(height: 10),
            ...rows.map(
              (row) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 6),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Text(
                        '${row.keys.first}:',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 12,
                          font: customFont,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 6,
                      child: pw.Text(
                        row.values.first,
                        style: pw.TextStyle(fontSize: 12, font: customFont),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final iconImage = pw.MemoryImage(
      (await rootBundle.load(
        'assets/icons/ic_location.png',
      )).buffer.asUint8List(),
    );

    // Build the PDF
    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(20),
        build:
            (context) => [
              // HEADER
              pw.Text(
                'Booking Summary : ',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.green,
                  font: customFont,
                ),
              ),
              pw.SizedBox(height: 17),

              // FARM INFO WITH IMAGE (larger)
              if (farmImage != null)
                pw.Container(
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    borderRadius: pw.BorderRadius.circular(12),
                    color: PdfColors.grey100,
                    boxShadow: [
                      pw.BoxShadow(
                        color: PdfColor.fromInt(0x1A000000),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(
                        width: 220,
                        height: 140,
                        child: pw.ClipRRect(
                          horizontalRadius: 12,
                          verticalRadius: 12,
                          child: pw.Image(farmImage, fit: pw.BoxFit.cover),
                        ),
                      ),
                      pw.SizedBox(width: 15),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              widget.booking.farm.name,
                              style: pw.TextStyle(
                                fontSize: 18,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.black,
                                font: customFont,
                              ),
                            ),
                            pw.SizedBox(height: 10),
                            pw.Text(
                              'Type: ${widget.booking.farm.propertyType}',
                              style: pw.TextStyle(
                                fontSize: 14,
                                font: customFont,
                              ),
                            ),
                            pw.SizedBox(height: 8),
                            pw.Text(
                              'No of Guests: ${widget.booking.guests.toString()}',
                              style: pw.TextStyle(
                                fontSize: 14,
                                font: customFont,
                              ),
                            ),
                            pw.SizedBox(height: 8),
                            pw.Text(
                              'Address: ${widget.booking.farm.location.address}',
                              style: pw.TextStyle(
                                fontSize: 14,
                                font: customFont,
                              ),
                              softWrap: true,
                              // Automatically wraps text to the next line
                              maxLines:
                                  null, // No limit on the number of lines (text will keep wrapping)
                            ),
                            pw.SizedBox(height: 8),
                            pw.Row(
                              children: [
                                pw.Image(iconImage, width: 15, height: 15),
                                pw.SizedBox(width: 5),
                                pw.UrlLink(
                                  destination:
                                      'https://www.google.com/maps/search/?api=1&query=${widget.booking.farm.location.latitude},${widget.booking.farm.location.longitude}',
                                  child: pw.Text(
                                    'Tap here to open in Google Maps',
                                    style: pw.TextStyle(
                                      color: PdfColors.green,
                                      font: customFont,
                                      fontSize: 14,
                                      decoration: pw.TextDecoration.underline,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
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

              pw.SizedBox(height: 20),

              // OWNER + GUEST INFO (side by side, equal height)
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: _buildCard(
                      title: 'Guest Info',
                      rows: [
                        {'Name': widget.booking.client.name},
                        {'Phone': widget.booking.client.phone},
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 20),
                  pw.Expanded(
                    child: _buildCard(
                      title: 'Owner Info',
                      rows: [
                        {'Phone': widget.booking.farm.ownerPhone},
                        {'Email': widget.booking.farm.ownerEmail},
                      ],
                    ),
                  ),
                ],
              ),

              // BOOKING INFO
              _buildCard(
                title: 'Booking Info',
                rows: [
                  {'Booking ID': widget.booking.id},
                  {'Status': widget.booking.getStatusText()},
                  {
                    'Booking Date': dateFormat.format(
                      widget.booking.bookingDatetime,
                    ),
                  },
                  {
                    'Check-in':
                        '${dateFormat.format(widget.booking.checkinDatetime)} – ${timeFormat.format(widget.booking.checkinDatetime)}',
                  },
                  {
                    'Check-out':
                        '${dateFormat.format(widget.booking.checkoutDatetime)} – ${timeFormat.format(widget.booking.checkoutDatetime)}',
                  },
                ],
              ),

              // PAYMENT INFO
              if (widget.booking.payment != null)
                _buildCard(
                  title: 'Payment Info',
                  rows: [
                    {
                      'Total':
                          '₹${widget.booking.payment!.totalAmount.toStringAsFixed(2)}',
                    },
                    {
                      'Advance':
                          '₹${widget.booking.payment!.advancePaid.toStringAsFixed(2)}',
                    },
                    {
                      'Pending':
                          '₹${widget.booking.payment!.pendingAmount.toStringAsFixed(2)}',
                    },
                  ],
                ),

              // NOTES
              if (widget.booking.notes != null &&
                  widget.booking.notes!.isNotEmpty)
                pw.Container(
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: pw.BorderRadius.circular(12),
                    boxShadow: [
                      pw.BoxShadow(
                        color: PdfColor.fromInt(0x1A000000),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Additional Notes',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          font: customFont,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        widget.booking.notes!,
                        style: pw.TextStyle(fontSize: 12, font: customFont),
                      ),
                    ],
                  ),
                ),
            ],
      ),
    );

    return pdf.save();
  }

  Future<Uint8List> _getMapImage() async {
    try {
      // Try to load the placeholder image
      final ByteData data = await rootBundle.load(
        'assets/images/map_placeholder.png',
      );
      return data.buffer.asUint8List();
    } catch (e) {
      // If the image doesn't exist, throw an exception to be caught by the caller
      throw Exception('Map image not available');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: const Text('Booking Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareBookingDetails,
            tooltip: 'Share',
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _downloadPdf,
            tooltip: 'Download PDF',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(),
            const SizedBox(height: 16),
            _buildFarmImages(),
            if (widget.booking.farmVideo != null &&
                widget.booking.farmVideo!.isNotEmpty)
              _buildFarmVideo(),
            const SizedBox(height: 16),
            _buildFarmInfo(),
            const SizedBox(height: 16),
            _buildGuestInfo(),
            const SizedBox(height: 16),
            _buildBookingInfo(),
            const SizedBox(height: 16),
            _buildPaymentInfo(),
            const SizedBox(height: 16),
            _buildMapSection(),
            if (widget.booking.notes != null &&
                widget.booking.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildNotes(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    final statusColor = widget.booking.getStatusColor();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Icon(Icons.circle, color: statusColor, size: 10),
                  const SizedBox(width: 8),
                  Text(
                    widget.booking.getStatusText(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Text(
              'Booking ID: ${widget.booking.id}',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmImages() {
    if (widget.booking.farmImages.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            'Farm Images',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: Stack(
            children: [
              PageView.builder(
                itemCount: widget.booking.farmImages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentImageIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedNetworkImage(
                        imageUrl: getGoogleDriveImageUrl(
                          widget.booking.farmImages[index],
                        ),
                        fit: BoxFit.cover,
                        placeholder:
                            (_, __) => Container(
                              color: Colors.grey[300],
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                        errorWidget:
                            (_, __, ___) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image, size: 40),
                            ),
                      ),
                    ),
                  );
                },
              ),
              // Page indicator
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.booking.farmImages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentImageIndex == index ? 10 : 8,
                      height: _currentImageIndex == index ? 10 : 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            _currentImageIndex == index
                                ? Theme.of(context).colorScheme.primary
                                : Colors.white.withOpacity(0.4),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFarmVideo() {
    if (_videoController == null || !_videoController!.value.isInitialized) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Farm Video',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () {
                setState(() {
                  _videoController!.play();
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.pause),
              onPressed: () {
                setState(() {
                  _videoController!.pause();
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFarmInfo() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Farm Information', icon: Icons.agriculture),
            const SizedBox(height: 16),
            _buildInfoRow('Farm Name', widget.booking.farm.name),
            _buildInfoRow('Property Type', widget.booking.farm.propertyType),
            _buildInfoRow('Area', '${widget.booking.farm.area} sq ft'),
            _buildInfoRow('Address', widget.booking.farm.location.address),
            _buildInfoRow('City', widget.booking.farm.location.city),
            _buildInfoRow('State', widget.booking.farm.location.state),
            const SizedBox(height: 24),
            _buildSectionTitle('Owner Information', icon: Icons.person),
            const SizedBox(height: 16),

            _buildInfoRow('Phone', widget.booking.farm.ownerPhone),
            _buildInfoRow('Email', widget.booking.farm.ownerEmail),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {required IconData icon}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildGuestInfo() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '👤 Guest Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Phone', widget.booking.client.phone),
            _buildInfoRow('Address', widget.booking.client.address),
            _buildInfoRow('Number of Guests', widget.booking.guests.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingInfo() {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🗓️ Booking Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Booking Date',
              dateFormat.format(widget.booking.bookingDatetime),
            ),
            _buildInfoRow(
              'Booking Time',
              timeFormat.format(widget.booking.bookingDatetime),
            ),
            _buildInfoRow(
              'Check-in Date',
              dateFormat.format(widget.booking.checkinDatetime),
            ),
            _buildInfoRow(
              'Check-in Time',
              timeFormat.format(widget.booking.checkinDatetime),
            ),
            _buildInfoRow(
              'Check-out Date',
              dateFormat.format(widget.booking.checkoutDatetime),
            ),
            _buildInfoRow(
              'Check-out Time',
              timeFormat.format(widget.booking.checkoutDatetime),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfo() {
    if (widget.booking.payment == null) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 3,
        child: const Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '💰 Payment Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text('Payment information not available'),
            ],
          ),
        ),
      );
    }

    final payment = widget.booking.payment!;
    final totalAmount = payment.totalAmount;
    final advancePaid = payment.advancePaid;
    final pendingAmount = payment.pendingAmount;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '💰 Payment Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Total Amount', '₹${totalAmount.toStringAsFixed(2)}'),
            _buildInfoRow('Advance Paid', '₹${advancePaid.toStringAsFixed(2)}'),
            _buildInfoRow(
              'Pending Amount',
              '₹${pendingAmount.toStringAsFixed(2)}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '📍 Farm Location',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: _launchDirections,
                  icon: const Icon(Icons.directions),
                  label: const Text('Get Directions'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 280,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child:
                    _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: LatLng(
                              widget.booking.farm.location.latitude,
                              widget.booking.farm.location.longitude,
                            ),
                            zoom: 15,
                          ),
                          markers: _markers,
                          onMapCreated: (controller) {
                            _mapController = controller;
                          },
                          myLocationEnabled: true,
                          myLocationButtonEnabled: true,
                          zoomControlsEnabled: false,
                          mapToolbarEnabled: false,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotes() {
    final notes = widget.booking.notes?.trim();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📝 Additional Notes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              notes != null && notes.isNotEmpty
                  ? notes
                  : 'No additional notes provided.',
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

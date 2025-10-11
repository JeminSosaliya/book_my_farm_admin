import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../utils/dio_client.dart';
import '../../utils/constants.dart';
import 'add_farm_screen.dart';
import 'farm_detail_screen.dart';
import 'package:intl/intl.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';

class FarmsScreen extends StatefulWidget {
  const FarmsScreen({super.key});

  @override
  State<FarmsScreen> createState() => _FarmsScreenState();
}

class _FarmsScreenState extends State<FarmsScreen> {
  final List<Map<String, dynamic>> _farms = [];
  List<Map<String, dynamic>> _filteredFarms = [];
  bool _isLoadingFarms = true;
  int _currentPage = 1;
  bool _hasMore = true;
  static const int _itemsPerPage = 50;
  bool _isLoadingMore = false;

  // Search and filter variables
  final TextEditingController _searchController = TextEditingController();
  ScrollController _scrollController = ScrollController();

  String _selectedPropertyType = 'All';
  String _selectedStatus = 'All';
  RangeValues _priceRange = const RangeValues(0, 50000);
  RangeValues _capacityRange = const RangeValues(0, 50);
  double _minRating = 0;
  DateTime? _startDate;
  DateTime? _endDate;
  Set<String> _selectedAmenities = {};

  // Property types from actual data
  final List<String> _propertyTypes = [
    'All',
    'Farm House',
    'Villa',
    'Resort',
    'Cottage',
  ];

  final List<String> _statusTypes = ['All', 'active', 'inactive'];

  // Available amenities based on actual data
  final List<String> _availableAmenities = [
    'Swimming Pool',
    'Garden',
    'BBQ Area',
    'WiFi',
    'Parking',
    'Farm Tour',
    'Playground',
    'Fishing',
    'Hiking Trails',
    'Horse Riding',
    'Gazebo',
    'Night Lighting',
    'Boating',
    'Cottage View',
    'Rain Dance Area',
    'Mini Theater',
  ];

  @override
  void initState() {
    super.initState();
    _fetchFarms();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
              _scrollController.position.maxScrollExtent &&
          !_isLoadingMore &&
          _hasMore) {
        _fetchFarms();
      }
    });
  }

  Future<void> _fetchFarms({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        setState(() {
          _currentPage = 1;
          _farms.clear();
          _filteredFarms.clear();
          _hasMore = true;
          _isLoadingFarms = true;
        });
      }
      if (!_hasMore) return;
      if (!isRefresh) {
        setState(() {
          if (_currentPage == 1) {
            _isLoadingFarms = true;
          } else {
            _isLoadingMore = true;
          }
        });
      }
      String url =
          '${ApiConfig.FARMS_ENDPOINT}?page=$_currentPage&limit=$_itemsPerPage';
      if (_selectedStatus != 'All') {
        url += '&status=${_selectedStatus.toLowerCase()}';
      }

      final Response response = await DioClient.instance.get(
        url,
        options: Options(
          headers: {
            'Authorization':
                'Bearer ${DioClient.instance.options.headers['Authorization']?.toString().split(' ').last}',
          },
        ),
      );
      log('Farms Url: $url');
      log('Farms API Response: ${response.data}');

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List<dynamic> farmsData = response.data['data'];
        print("-------------------------------------------------------------");
        print("Farms Data New Response:------> $farmsData");
        print("-------------------------------------------------------------");
        print("Farms Data Length:------> ${farmsData.length}");
        setState(() {
          if (farmsData.isNotEmpty) {
            _farms.addAll(
              farmsData.map(
                (farm) => {
                  'id': farm['id'],
                  'name': farm['name'],
                  'description': farm['description'],
                  'normalPrice': farm['normalDiscountedPrice'],
                  'holidayPrice': farm['holidayDiscountedPrice'],
                  'bedrooms': farm['bedrooms'],
                  'acBedroom': farm['acBedroom'],
                  'capacity': farm['capacity'],
                  'averageRating': farm['averageRating']?.toDouble() ?? 0.0,
                  'status': farm['status'],
                  'images': farm['images'],
                  'address': farm['address'],
                  'amenities': farm['amenities'],
                  'propertyType': farm['propertyType'],
                },
              ),
            );
            _currentPage++;
          }
          if (farmsData.length < _itemsPerPage) {
            _hasMore = false;
          }
          _applyFilters();
          _isLoadingFarms = false;
          _isLoadingMore = false;
        });
      } else {
        throw Exception('Failed to fetch farms: ${response.statusMessage}');
      }
    } catch (e) {
      log('Error fetching farms 1: $e');
      setState(() {
        _isLoadingFarms = false;
        _isLoadingMore = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading farms: $e')));
      }
    }
  }

  void _updateFilterRanges() {
    if (_farms.isEmpty) return;

    // Find min and max prices from actual data
    double minPrice = double.infinity;
    double maxPrice = 0;
    int maxCapacity = 0;

    for (Map<String, dynamic> farm in _farms) {
      final double normalPrice = farm['normalPrice']?.toDouble() ?? 0.0;
      final int capacity =
          int.tryParse(farm['capacity']?.toString() ?? '0') ?? 0;

      if (normalPrice < minPrice) minPrice = normalPrice;
      if (normalPrice > maxPrice) maxPrice = normalPrice;
      if (capacity > maxCapacity) maxCapacity = capacity;
    }

    // Round price ranges to nearest thousands for better UX
    minPrice = (minPrice / 1000).floor() * 1000;
    maxPrice = ((maxPrice + 999) / 1000).ceil() * 1000;

    // Update ranges only if we have valid data
    if (maxPrice > 0) {
      setState(() {
        _priceRange = RangeValues(minPrice, maxPrice);
      });
    }

    if (maxCapacity > 0) {
      setState(() {
        _capacityRange = RangeValues(0, maxCapacity.toDouble());
      });
    }
  }

  Future<void> _navigateToAddFarm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddFarmScreen()),
    );
    if (result == true) {
      await _fetchFarms();
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredFarms =
          _farms.where((Map<String, dynamic> farm) {
            // Filter by search query
            final String searchQuery = _searchController.text.toLowerCase();
            if (searchQuery.isNotEmpty) {
              final String name = farm['name']?.toString().toLowerCase() ?? '';
              final String city =
                  farm['address']?['city']?.toString().toLowerCase() ?? '';
              final String propertyType =
                  farm['propertyType']?.toString().toLowerCase() ?? '';

              if (!name.contains(searchQuery) &&
                  !city.contains(searchQuery) &&
                  !propertyType.contains(searchQuery)) {
                return false;
              }
            }
            // Filter by property type
            if (_selectedPropertyType != 'All' &&
                farm['propertyType'] != _selectedPropertyType) {
              return false;
            }
            // Filter by status - fixed to properly check status
            if (_selectedStatus != 'All') {
              final String farmStatus =
                  farm['status']?.toString().toLowerCase() ?? '';
              if (farmStatus != _selectedStatus.toLowerCase()) {
                return false;
              }
            }
            // Filter by price range
            final double normalPrice = farm['normalPrice']?.toDouble() ?? 0.0;
            if (normalPrice < _priceRange.start ||
                normalPrice > _priceRange.end) {
              return false;
            }
            // Filter by gathering capacity
            final int gatheringCapacity =
                int.tryParse(farm['capacity']?.toString() ?? '0') ?? 0;
            if (gatheringCapacity < _capacityRange.start.toInt() ||
                gatheringCapacity > _capacityRange.end.toInt()) {
              return false;
            }
            // Filter by rating
            final double rating = farm['averageRating']?.toDouble() ?? 0.0;
            if (rating < _minRating) {
              return false;
            }
            // Filter by availability dates
            if (_startDate != null && _endDate != null) {
              final String startDateStr = farm['availability']['startDate'];
              final String endDateStr = farm['availability']['endDate'];

              final DateTime farmStartDate = DateTime.parse(startDateStr);
              final DateTime farmEndDate = DateTime.parse(endDateStr);

              if (_startDate!.isAfter(farmEndDate) ||
                  _endDate!.isBefore(farmStartDate)) {
                return false;
              }
            }
            // Filter by amenities
            if (_selectedAmenities.isNotEmpty) {
              final List<dynamic> farmAmenities = farm['amenities'] ?? [];
              for (final amenity in _selectedAmenities) {
                if (!farmAmenities.contains(amenity)) {
                  return false;
                }
              }
            }

            return true;
          }).toList();
    });
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedPropertyType = 'All';
      _selectedStatus = 'All';
      _minRating = 0;
      _startDate = null;
      _endDate = null;
      _selectedAmenities = {};
      // Reset ranges to current data ranges
      _updateFilterRanges();

      _filteredFarms = List.from(_farms);
    });
  }

  Widget _buildPriceRangeFilter() {
    final bool hasValidRange = _priceRange.end > _priceRange.start;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Price Range (₹)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        if (hasValidRange) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${NumberFormat('#,##,###').format(_priceRange.start.round())}',
                style: const TextStyle(fontSize: 14),
              ),
              Text(
                '₹${NumberFormat('#,##,###').format(_priceRange.end.round())}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          RangeSlider(
            values: _priceRange,
            min: _priceRange.start,
            max: _priceRange.end,
            divisions: 20,
            labels: RangeLabels(
              '₹${NumberFormat('#,##,###').format(_priceRange.start.round())}',
              '₹${NumberFormat('#,##,###').format(_priceRange.end.round())}',
            ),
            onChanged: (RangeValues values) {
              setState(() {
                _priceRange = values;
              });
            },
          ),
        ] else
          const Text(
            'No price data available',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }

  Widget _buildCapacityRangeFilter() {
    final bool hasValidRange = _capacityRange.end > _capacityRange.start;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gathering Capacity',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        if (hasValidRange) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_capacityRange.start.round()} people',
                style: const TextStyle(fontSize: 14),
              ),
              Text(
                '${_capacityRange.end.round()} people',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          RangeSlider(
            values: _capacityRange,
            min: _capacityRange.start,
            max: _capacityRange.end,
            divisions: _capacityRange.end.round(),
            labels: RangeLabels(
              '${_capacityRange.start.round()} people',
              '${_capacityRange.end.round()} people',
            ),
            onChanged: (RangeValues values) {
              setState(() {
                _capacityRange = values;
              });
            },
          ),
        ] else
          const Text(
            'No capacity data available',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }

  void _showFilterDrawer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            maxChildSize: 0.9,
            minChildSize: 0.5,
            expand: false,
            builder: (BuildContext context, ScrollController scrollController) {
              return StatefulBuilder(
                builder: (
                  BuildContext context,
                  void Function(void Function()) setState,
                ) {
                  return SingleChildScrollView(
                    controller: scrollController,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Filter Farms',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  _resetFilters();
                                  Navigator.pop(context);
                                  _applyFilters();
                                },
                                child: const Text('Reset'),
                              ),
                            ],
                          ),
                          const Divider(),
                          const SizedBox(height: 16),
                          const Text(
                            'Status',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children:
                                _statusTypes.map((String status) {
                                  return ChoiceChip(
                                    label: Text(status.toUpperCase()),
                                    selected: _selectedStatus == status,
                                    onSelected: (bool selected) {
                                      setState(() {
                                        _selectedStatus =
                                            selected ? status : 'All';
                                      });
                                    },
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Property Type',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children:
                                _propertyTypes.map((String type) {
                                  return ChoiceChip(
                                    label: Text(type),
                                    selected: _selectedPropertyType == type,
                                    onSelected: (bool selected) {
                                      setState(() {
                                        _selectedPropertyType =
                                            selected ? type : 'All';
                                      });
                                    },
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: 16),
                          _buildPriceRangeFilter(),
                          const SizedBox(height: 16),
                          _buildCapacityRangeFilter(),
                          const SizedBox(height: 16),
                          const Text(
                            'Minimum Rating',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Slider(
                            value: _minRating,
                            min: 0,
                            max: 5,
                            divisions: 10,
                            label: _minRating.toString(),
                            onChanged: (value) {
                              setState(() {
                                _minRating = value;
                              });
                            },
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (int i = 1; i <= 5; i++)
                                IconButton(
                                  icon: Icon(
                                    i <= _minRating
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: Colors.amber,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _minRating = i.toDouble();
                                    });
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Availability Dates',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final DateTime? picked =
                                        await showDatePicker(
                                          context: context,
                                          initialDate:
                                              _startDate ?? DateTime.now(),
                                          firstDate: DateTime.now(),
                                          lastDate: DateTime.now().add(
                                            const Duration(days: 365),
                                          ),
                                        );
                                    if (picked != null) {
                                      setState(() {
                                        _startDate = picked;
                                      });
                                    }
                                  },
                                  icon: const Icon(Icons.calendar_today),
                                  label: Text(
                                    _startDate != null
                                        ? DateFormat(
                                          'MMM dd, yyyy',
                                        ).format(_startDate!)
                                        : 'Start Date',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final DateTime?
                                    picked = await showDatePicker(
                                      context: context,
                                      initialDate: _endDate ?? DateTime.now(),
                                      firstDate: _startDate ?? DateTime.now(),
                                      lastDate: DateTime.now().add(
                                        const Duration(days: 365),
                                      ),
                                    );
                                    if (picked != null) {
                                      setState(() {
                                        _endDate = picked;
                                      });
                                    }
                                  },
                                  icon: const Icon(Icons.calendar_today),
                                  label: Text(
                                    _endDate != null
                                        ? DateFormat(
                                          'MMM dd, yyyy',
                                        ).format(_endDate!)
                                        : 'End Date',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Amenities',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                                _availableAmenities.map((String amenity) {
                                  final isSelected = _selectedAmenities
                                      .contains(amenity);
                                  return FilterChip(
                                    label: Text(amenity),
                                    selected: isSelected,
                                    onSelected: (bool selected) {
                                      setState(() {
                                        if (selected) {
                                          _selectedAmenities.add(amenity);
                                        } else {
                                          _selectedAmenities.remove(amenity);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _applyFilters();
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              child: const Text('Apply Filters'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Farms',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        // actions: [
        //   IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchFarms),
        // ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search farms...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onChanged: (value) {
                      _applyFilters();
                    },
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: _showFilterDrawer,
                  icon: const Icon(Icons.filter_list),
                  tooltip: 'Filter',
                  style: IconButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    foregroundColor:
                        Theme.of(context).colorScheme.onPrimaryContainer,
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child:
                _filteredFarms.isEmpty
                    ? (_isLoadingFarms || _isLoadingMore
                        ? const Center(child: CircularProgressIndicator())
                        : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.agriculture,
                                size: 64,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No farms found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: _navigateToAddFarm,
                                icon: const Icon(Icons.add),
                                label: const Text('Add Your First Farm'),
                              ),
                            ],
                          ),
                        ))
                    : RefreshIndicator(
                      onRefresh: () => _fetchFarms(isRefresh: true),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        // Updated: Adjusted itemCount to include bottom loader only when _isLoadingMore
                        itemCount:
                            _filteredFarms.length + (_isLoadingMore ? 1 : 0),
                        itemBuilder: (BuildContext context, int index) {
                          if (index < _filteredFarms.length) {
                            final Map<String, dynamic> farm =
                                _filteredFarms[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _FarmCard(
                                farm: farm,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (BuildContext context) =>
                                              FarmDetailScreen(
                                                farmId: farm['id'],
                                              ),
                                    ),
                                  );
                                },
                              ),
                            );
                          } else {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                        },
                      ),
                    ),
          ),
        ],
      ),
      floatingActionButton:
          _farms.isNotEmpty
              ? FloatingActionButton(
                onPressed: _navigateToAddFarm,
                child: const Icon(Icons.add),
              )
              : null,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _FarmCard extends StatefulWidget {
  final Map<String, dynamic> farm;
  final VoidCallback onTap;

  const _FarmCard({required this.farm, required this.onTap});

  @override
  State<_FarmCard> createState() => _FarmCardState();
}

class _FarmCardState extends State<_FarmCard> {
  int _currentImageIndex = 0;

  String _getGoogleDriveImageUrl(String url) {
    // Extract file ID from different Google Drive URL formats
    String? fileId;

    if (url.contains('?id=')) {
      // Handle URLs with ?id= parameter
      fileId = Uri.parse(url).queryParameters['id'];
    } else {
      // Handle URLs with /d/ format
      final RegExp regExp = RegExp(r'/d/([a-zA-Z0-9_-]+)');
      final match = regExp.firstMatch(url);
      fileId = match?.group(1);
    }

    if (fileId != null) {
      return 'https://drive.google.com/uc?export=view&id=$fileId';
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                if (widget.farm['images']?.isNotEmpty ?? false)
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: FlutterCarousel(
                      options: CarouselOptions(
                        viewportFraction: 1.0,
                        autoPlay: true,
                        autoPlayInterval: const Duration(seconds: 3),
                        autoPlayAnimationDuration: const Duration(
                          milliseconds: 800,
                        ),
                        autoPlayCurve: Curves.fastOutSlowIn,
                        onPageChanged: (
                          int index,
                          CarouselPageChangedReason reason,
                        ) {
                          setState(() {
                            _currentImageIndex = index;
                          });
                        },
                      ),
                      items:
                          (widget.farm['images'] as List).map((
                            dynamic imageUrl,
                          ) {
                            return Builder(
                              builder: (BuildContext context) {
                                return Image.network(
                                  _getGoogleDriveImageUrl(imageUrl),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (
                                    BuildContext context,
                                    Object error,
                                    StackTrace? stackTrace,
                                  ) {
                                    return Container(
                                      color: Colors.grey[200],
                                      child: const Center(
                                        child: Icon(
                                          Icons.image_not_supported,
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
                  ),
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children:
                        (widget.farm['images'] as List).asMap().entries.map((
                          MapEntry<int, dynamic> entry,
                        ) {
                          return Container(
                            width: 8.0,
                            height: 8.0,
                            margin: const EdgeInsets.symmetric(horizontal: 4.0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(
                                _currentImageIndex == entry.key ? 0.9 : 0.4,
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.farm['averageRating'].toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              widget.farm['status'] == 'active'
                                  ? Colors.green.withOpacity(0.9)
                                  : Colors.red.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.farm['status'].toString().toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Text(
                      widget.farm['name'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${widget.farm['address']?['city'] ?? 'Unknown City'}, ${widget.farm['address']?['state'] ?? 'Unknown State'}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.farm['description'],
                    style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹${widget.farm['normalPrice']}',
                        style: TextStyle(
                          fontSize: 20,
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFeatureChip(
                              context,
                              '${(widget.farm['bedrooms'] ?? 0) + (widget.farm['acBedroom'] ?? 0)} beds',
                              Icons.bed,
                            ),
                            const SizedBox(width: 8),
                            _buildFeatureChip(
                              context,
                              '${widget.farm['capacity']} guests',
                              Icons.people,
                            ),
                          ],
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
    );
  }

  Widget _buildFeatureChip(BuildContext context, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:developer';

import 'package:book_my_farm_admin/models/booking.dart';
import 'package:book_my_farm_admin/providers/analytics_provider.dart';
import 'package:book_my_farm_admin/providers/auth_provider.dart';
import 'package:book_my_farm_admin/providers/banner_provider.dart';
import 'package:book_my_farm_admin/providers/booking_status_provider.dart';
import 'package:book_my_farm_admin/providers/farm_provider.dart';
import 'package:book_my_farm_admin/providers/notification_provider.dart';
import 'package:book_my_farm_admin/screens/banner/banner_management_screen.dart';
import 'package:book_my_farm_admin/screens/bookings/booking_details_screen.dart';
import 'package:book_my_farm_admin/screens/bookings/bookings_screen.dart';
import 'package:book_my_farm_admin/screens/bookings/today_bookings_screen.dart';
import 'package:book_my_farm_admin/screens/farms/farms_screen.dart';
import 'package:book_my_farm_admin/screens/notifications/notification_screen.dart';
import 'package:book_my_farm_admin/utils/image_utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  int _currentBannerIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      // await _loadData();
      _loadData();
      // await updateFcmToken();
    });
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      String? response =
          await context.read<AnalyticsProvider>().fetchDashboardAnalytics();
      if (response == "Please authenticate") {

      }
      // Fetch farms
      try {
        await context.read<FarmProvider>().fetchFarms();
      } catch (e) {
        log('Error loading farms: $e');
      }

      // Fetch banners
      try {
        await context.read<BannerProvider>().fetchBanners();
      } catch (e) {
        log('Error loading banners: $e');
      }

      // Initialize booking status provider
      await context.read<BookingStatusProvider>().refreshStatuses();

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (mounted) {
        log('Error loading data: $e');
        // ScaffoldMessenger.of(
        //   context,
        // ).showSnackBar(SnackBar(content: Text('Error loading data: $e')));
      }
    }
  }

  Future<void> updateFcmToken() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final AuthProvider authProvider = Provider.of<AuthProvider>(
        context,
        listen: false,
      );
      await authProvider.updateFcmToken();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleLogout() async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder:
          (BuildContext context) => AlertDialog(
            title: const Text('Logout'),
            content: const Text('Are you sure you want to logout?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Logout'),
              ),
            ],
          ),
    );

    if (shouldLogout == true && mounted) {
      try {
        await context.read<AuthProvider>().logout();
        if (mounted) {
          // Navigate to login and clear all previous routes
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/login', (Route route) => false);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error logging out: $e')));
        }
      }
    }
  }

  Widget _buildBannerSection() {
    return Consumer<BannerProvider>(
      builder: (
        BuildContext context,
        BannerProvider bannerProvider,
        Widget? child,
      ) {
        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 8, 43, 91),
                Color.fromARGB(255, 42, 79, 157),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 25,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width * 0.06,
              vertical: MediaQuery.of(context).size.height * 0.03,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Description
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).size.height * 0.02,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Banner Management',
                        style: Theme.of(
                          context,
                        ).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 28,
                          letterSpacing: 1.1,
                        ),
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.01,
                      ),
                      Text(
                        'Manage your promotional banners effortlessly and beautifully',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                // Add Banner Button
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).size.height * 0.02,
                  ),
                  child: Center(
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.7,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (BuildContext context) =>
                                      const BannerManagementScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text(
                          'Add Banner',
                          style: TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.blue,

                          backgroundColor: Colors.white.withOpacity(0.8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal:
                                MediaQuery.of(context).size.width * 0.06,
                            vertical:
                                MediaQuery.of(context).size.height * 0.015,
                          ),
                          elevation: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                // Loading or Empty State Display
                if (bannerProvider.isLoading)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.all(
                        MediaQuery.of(context).size.height * 0.03,
                      ),
                      child: const CircularProgressIndicator(
                        strokeWidth: 4,
                        color: Colors.white,
                      ),
                    ),
                  )
                else if (bannerProvider.banners.isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.all(
                        MediaQuery.of(context).size.height * 0.02,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: MediaQuery.of(context).size.width * 0.2,
                            color: Colors.white.withOpacity(0.5),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.02,
                          ),
                          Text(
                            'No banners available',
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 24,
                            ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.01,
                          ),
                          Text(
                            'Click "Add Banner" to create your first banner.',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Column(children: [_buildBannerCarousel()]),
                // Your existing banner carousel logic
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBannerCarousel() {
    return Consumer<BannerProvider>(
      builder: (
        BuildContext context,
        BannerProvider bannerProvider,
        Widget? child,
      ) {
        final activeBanners =
            bannerProvider.banners.where((banner) => banner.isActive).toList();

        if (activeBanners.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            FlutterCarousel(
              items:
                  activeBanners.map((banner) {
                    return Builder(
                      builder: (BuildContext context) {
                        return Container(
                          width: MediaQuery.of(context).size.width * 0.99,
                          margin: EdgeInsets.symmetric(
                            horizontal:
                                MediaQuery.of(context).size.width * 0.01,
                            vertical: MediaQuery.of(context).size.width * 0.02,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CachedNetworkImage(
                                  imageUrl: getGoogleDriveImageUrl(
                                    banner.image,
                                  ),
                                  fit: BoxFit.cover,
                                  placeholder:
                                      (BuildContext context, String url) =>
                                          Container(
                                            color:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.surfaceVariant,
                                            child: const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          ),
                                  errorWidget:
                                      (
                                        BuildContext context,
                                        String url,
                                        Object error,
                                      ) => Container(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.surfaceVariant,
                                        child: Icon(
                                          Icons.error,
                                          color:
                                              Theme.of(
                                                context,
                                              ).colorScheme.error,
                                        ),
                                      ),
                                ),
                                Container(
                                  alignment: Alignment.bottomLeft,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        Colors.black.withOpacity(0.5),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                  child: Text(
                                    banner.title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
              options: CarouselOptions(
                showIndicator: false,
                height: 150,
                // <<<<<<<<<< HERE: Fix height to small value like 80
                enlargeCenterPage: true,
                autoPlay: true,
                autoPlayCurve: Curves.easeInOut,
                enableInfiniteScroll: true,
                autoPlayAnimationDuration: const Duration(milliseconds: 800),
                viewportFraction: 0.9,
                aspectRatio: 16 / 4,
                // optional: makes it more wide looking
                onPageChanged: (int index, CarouselPageChangedReason reason) {
                  setState(() {
                    _currentBannerIndex = index;
                  });
                },
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.02),
            // Single, modern indicator with different color
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:
                  activeBanners.asMap().entries.map((entry) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width:
                          _currentBannerIndex == entry.key
                              ? MediaQuery.of(context).size.width * 0.05
                              : MediaQuery.of(context).size.width * 0.03,
                      height:
                          _currentBannerIndex == entry.key
                              ? MediaQuery.of(context).size.width * 0.05
                              : MediaQuery.of(context).size.width * 0.03,
                      margin: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width * 0.015,
                      ),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            _currentBannerIndex == entry.key
                                ? Colors
                                    .blue // Change to a different color
                                : Colors.blue.withOpacity(0.4),
                      ),
                    );
                  }).toList(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Dashboard',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications),
                Consumer<NotificationProvider>(
                  builder: (
                    BuildContext context,
                    NotificationProvider provider,
                    Widget? child,
                  ) {
                    if (provider.unreadCount > 0) {
                      return Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 12,
                            minHeight: 12,
                          ),
                          child: Text(
                            '${provider.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (BuildContext context) => const NotificationScreen(),
                ),
              );
            },
            tooltip: 'Notifications',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SafeArea(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildActiveUsers(),
                          const SizedBox(height: 15),
                          // Stats Cards
                          _buildStatsGrid(isTablet),
                          const SizedBox(height: 15),

                          _buildBannerSection(),
                          const SizedBox(height: 15),

                          // Today's Bookings
                          _buildTodayBookings(),

                          // Active Users
                        ],
                      ),
                    ),
                  ),
                ),
      ),
    );
  }

  Widget _buildStatsGrid(bool isTablet) {
    return Consumer<AnalyticsProvider>(
      builder: (
        BuildContext context,
        AnalyticsProvider analyticsProvider,
        Widget? child,
      ) {
        final Map<String, dynamic> analytics = analyticsProvider.dashboardData;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isTablet ? 4 : 2,
            childAspectRatio: isTablet ? 1.5 : 1.2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: 4,
          itemBuilder: (BuildContext context, int index) {
            switch (index) {
              case 0:
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (BuildContext context) => const FarmsScreen(),
                      ),
                    );
                  },
                  child: _StatCard(
                    title: 'Active\nFarms',
                    value: analytics['activeFarms']?.toString() ?? '0',
                    icon: Icons.agriculture,
                    color: Colors.green,
                    gradient: const LinearGradient(
                      colors: [Colors.green, Colors.lightGreen],
                    ),
                  ),
                );
              case 1:
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (BuildContext context) => const BookingsScreen(),
                      ),
                    );
                  },
                  child: _StatCard(
                    title: 'Total\nBookings',
                    value: analytics['totalBookings']?.toString() ?? '0',
                    icon: Icons.calendar_today,
                    color: Colors.blue,
                    gradient: const LinearGradient(
                      colors: [Colors.blue, Colors.lightBlue],
                    ),
                  ),
                );
              case 2:
                return _StatCard(
                  title: 'Total\nSales',
                  value: NumberFormat.currency(
                    symbol: '₹ ',
                  ).format(analytics['totalSales'] ?? 0),
                  icon: Icons.attach_money,
                  color: Colors.orange,
                  gradient: const LinearGradient(
                    colors: [Colors.orange, Colors.amber],
                  ),
                );
              case 3:
                return _StatCard(
                  title: 'Total\nRevenue',
                  value: NumberFormat.currency(
                    symbol: '₹ ',
                  ).format(analytics['totalRevenue'] ?? 0),
                  icon: Icons.account_balance_wallet,
                  color: Colors.red,
                  gradient: const LinearGradient(
                    colors: [Colors.red, Colors.orange],
                  ),
                );
              default:
                return const SizedBox.shrink();
            }
          },
        );
      },
    );
  }

  Widget _buildTodayBookings() {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Consumer<BookingStatusProvider>(
      builder: (
        BuildContext context,
        BookingStatusProvider bookingStatusProvider,
        Widget? child,
      ) {
        final List<Booking> todayBookings = bookingStatusProvider.todayBookings;

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Bookings Made Today",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _navigateToTodayBookings,
                      icon: const Icon(Icons.visibility, size: 16),
                      label: const Text('View All'),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (todayBookings.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 48,
                            color: colorScheme.onSurface.withOpacity(0.5),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No bookings for today',
                            style: TextStyle(
                              fontSize: 16,
                              color: colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: todayBookings.length,
                    itemBuilder: (BuildContext context, int index) {
                      final booking = todayBookings[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (BuildContext context) =>
                                      BookingDetailsScreen(booking: booking),
                            ),
                          );
                        },
                        child: _TodayBookingCard(booking: booking),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveUsers() {
    return Consumer<AnalyticsProvider>(
      builder: (
        BuildContext context,
        AnalyticsProvider analyticsProvider,
        Widget? child,
      ) {
        final activeUsers =
            analyticsProvider.dashboardData['activeUsersToday'] ?? 0;
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Colors.purple, Colors.deepPurple],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.people,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Active Users',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          activeUsers.toString(),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Today's total online users",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _navigateToTodayBookings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (BuildContext context) => TodayBookingsScreen(
              bookingStatusProvider: Provider.of<BookingStatusProvider>(
                context,
                listen: false,
              ),
            ),
      ),
    );
  }

  Widget _buildStatsCard(String title, dynamic value, IconData icon) {
    String displayValue;
    if (value is int) {
      displayValue = value.toString();
    } else if (value is double) {
      displayValue = '₹${value.toStringAsFixed(2)}';
    } else {
      displayValue = value.toString();
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              displayValue,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Gradient gradient;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    Provider.of<BookingStatusProvider>(context, listen: false);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: gradient,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 24, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayBookingCard extends StatelessWidget {
  final Booking booking;

  const _TodayBookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final DateFormat dateFormat = DateFormat('MMM dd, yyyy');
    final DateFormat timeFormat = DateFormat('hh:mm a');

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (BuildContext context) =>
                      BookingDetailsScreen(booking: booking),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            children: [
              /// Header Row
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: colorScheme.primary.withOpacity(0.1),
                    child: Icon(Icons.apartment, color: colorScheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.farm.name,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          booking.client.name,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: booking.getStatusColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      booking.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: booking.getStatusColor(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              /// Booking Info Row
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    "Booked: ${dateFormat.format(booking.bookingDatetime)}",
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),

              /// Check-in, Check-out, and Payment Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoBlock(
                    title: "Check-in",
                    date: booking.checkInDatetime,
                    time: booking.checkinTime,
                    dateFormat: dateFormat,
                    timeFormat: timeFormat,
                    textTheme: textTheme,
                    colorScheme: colorScheme,
                  ),
                  _buildInfoBlock(
                    title: "Check-out",
                    date: booking.checkoutDatetime,
                    time: booking.checkoutTime,
                    dateFormat: dateFormat,
                    timeFormat: timeFormat,
                    textTheme: textTheme,
                    colorScheme: colorScheme,
                  ),
                  _buildPaymentInfo(textTheme, colorScheme),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBlock({
    required String title,
    required String time,
    required DateTime date,
    required DateFormat dateFormat,
    required DateFormat timeFormat,
    required TextTheme textTheme,
    required ColorScheme colorScheme,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _labelStyle(textTheme, colorScheme)),
        Text(dateFormat.format(date), style: textTheme.bodyMedium),
        Text(
          time,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentInfo(TextTheme textTheme, ColorScheme colorScheme) {
    if (booking.payment == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text("Total", style: _labelStyle(textTheme, colorScheme)),
          Text(
            "Not Available",
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text("Total", style: _labelStyle(textTheme, colorScheme)),
        Text(
          "₹${booking.payment!.totalAmount.toStringAsFixed(2)}",
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
        ),
        Text(
          "Dep: ₹${booking.payment!.advancePaid.toStringAsFixed(2)}",
          style: textTheme.bodySmall?.copyWith(color: Colors.green),
        ),
      ],
    );
  }

  TextStyle _labelStyle(TextTheme textTheme, ColorScheme colorScheme) {
    return textTheme.bodySmall!.copyWith(
      color: colorScheme.onSurface.withOpacity(0.6),
      fontWeight: FontWeight.w500,
    );
  }
}

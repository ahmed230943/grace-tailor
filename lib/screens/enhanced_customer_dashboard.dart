import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../database_helper.dart';
import '../models/tailor.dart' as models;
import '../models/design.dart' as models;
import '../models/booking.dart' as models;
import '../models/measurement.dart' as models;
import '../models/pickup_request.dart' as models;
import 'visual_booking_screen.dart';
import 'measurements_screen.dart';
import 'pickup_request_screen.dart';
import '../widgets/measurement_dummy.dart';
import '../services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EnhancedCustomerDashboard extends StatefulWidget {
  const EnhancedCustomerDashboard({super.key});

  @override
  State<EnhancedCustomerDashboard> createState() => _EnhancedCustomerDashboardState();
}

class _EnhancedCustomerDashboardState extends State<EnhancedCustomerDashboard>
    with SingleTickerProviderStateMixin {
  final AppDatabase _db = DatabaseHelper.instance.database;
  final AuthService _authService = AuthService();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  models.Tailor? _tailor;
  List<models.Design> _designs = [];
  List<models.Booking> _myBookings = [];
  List<models.PickupRequest> _myPickupRequests = [];
  String? _customerName;
  String? _customerEmail;
  String? _customerPhone;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _loadUserData();
    _loadData();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final user = _authService.currentUser;
    if (user != null) {
      final userData = await _authService.getUserData(user.uid);
      if (userData != null) {
        setState(() {
          _customerName = userData['name'] as String? ?? user.displayName;
          _customerEmail = user.email;
          _customerPhone = userData['phone'] as String?;
        });
      } else {
        setState(() {
          _customerName = user.displayName;
          _customerEmail = user.email;
        });
      }
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final tailor = await _db.getTailor();
      final designs = await _db.getAllDesigns();
      final allBookings = await _db.getAllBookings();
      final allPickupRequests = await _db.getAllPickupRequests();

      final List<models.Booking> myBookings = _customerName != null
          ? allBookings.where((b) => b.customerName == _customerName).toList()
          : <models.Booking>[];

      final List<models.PickupRequest> myPickupRequests =
          (_customerEmail != null || _customerName != null)
              ? allPickupRequests
                  .where((p) =>
                      (_customerEmail != null && p.customerEmail == _customerEmail) ||
                      (_customerName != null && p.customerName == _customerName))
                  .toList()
              : <models.PickupRequest>[];

      setState(() {
        _tailor = tailor;
        _designs = designs;
        _myBookings = myBookings;
        _myPickupRequests = myPickupRequests;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.teal,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Welcome, $_customerName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                centerTitle: true,
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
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
                    if (confirm == true) {
                      await _authService.signOut();
                    }
                  },
                ),
              ],
            ),

            // Tailor Info Section
            SliverToBoxAdapter(
              child: _buildTailorInfoSection(),
            ),

            // Quick Actions
            SliverToBoxAdapter(
              child: _buildQuickActions(),
            ),

            // Designs Section
            SliverToBoxAdapter(
              child: _buildDesignsSection(),
            ),

            // Bookings Section
            SliverToBoxAdapter(
              child: _buildBookingsSection(),
            ),

            // Measurements Section
            SliverToBoxAdapter(
              child: _buildMeasurementsSection(),
            ),

            // Pickup Requests Section
            SliverToBoxAdapter(
              child: _buildPickupRequestsSection(),
            ),

            // Bottom Padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 40),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTailorInfoSection() {
    if (_tailor == null) {
      return Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(40),
        child: const Center(
          child: Text('Tailor information not available yet.'),
        ),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(20),
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.teal.withOpacity(0.1),
                  Colors.blue.withOpacity(0.1),
                ],
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: _tailor!.photo != null && _tailor!.photo!.isNotEmpty
                      ? (_tailor!.photo!.startsWith('data:')
                          ? MemoryImage(base64Decode(_tailor!.photo!.split(',')[1]))
                              as ImageProvider
                          : CachedNetworkImageProvider(_tailor!.photo!) as ImageProvider)
                      : null,
                  child: _tailor!.photo == null || _tailor!.photo!.isEmpty
                      ? const Icon(Icons.person, size: 50)
                      : null,
                ),
                const SizedBox(height: 16),
                Text(
                  _tailor!.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _tailor!.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: _buildActionCard(
              'Book Now',
              Icons.event,
              Colors.blue,
              () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VisualBookingScreen(
                      customerName: _customerName,
                      customerEmail: _customerEmail,
                      customerPhone: _customerPhone,
                    ),
                  ),
                );
                if (result == true) {
                  _loadData();
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              'Measurements',
              Icons.straighten,
              Colors.purple,
              () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MeasurementsScreen(
                      customerName: _customerName,
                      customerEmail: _customerEmail,
                      customerPhone: _customerPhone,
                    ),
                  ),
                );
                if (result == true) {
                  _loadData();
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              'Pickup',
              Icons.local_shipping,
              Colors.orange,
              () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PickupRequestScreen(
                      customerName: _customerName,
                      customerEmail: _customerEmail,
                      customerPhone: _customerPhone,
                    ),
                  ),
                );
                if (result == true) {
                  _loadData();
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String label, IconData icon, Color color, VoidCallback onTap) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(0.1),
                  color.withOpacity(0.05),
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesignsSection() {
    return _buildSection(
      title: 'Available Designs',
      icon: Icons.design_services,
      child: _designs.isEmpty
          ? _buildEmptyState('No designs available', 'Check back later!', Icons.design_services)
          : SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _designs.length,
                itemBuilder: (context, index) {
                  return _buildDesignCard(_designs[index], index);
                },
              ),
            ),
    );
  }

  Widget _buildDesignCard(models.Design design, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 100)),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: design.photo != null && design.photo!.isNotEmpty
                      ? (design.photo!.startsWith('data:')
                          ? Image.memory(
                              base64Decode(design.photo!.split(',')[1]),
                              fit: BoxFit.cover,
                            )
                          : CachedNetworkImage(
                              imageUrl: design.photo!,
                              fit: BoxFit.cover,
                            ))
                      : Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.image, size: 50),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      design.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${design.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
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
  }

  Widget _buildBookingsSection() {
    return _buildSection(
      title: 'My Bookings',
      icon: Icons.event,
      child: _myBookings.isEmpty
          ? _buildEmptyState(
              'No bookings yet',
              'Book your suit now!',
              Icons.event_busy,
              actionButton: ElevatedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VisualBookingScreen(
                        customerName: _customerName,
                        customerEmail: _customerEmail,
                        customerPhone: _customerPhone,
                      ),
                    ),
                  );
                  if (result == true) {
                    _loadData();
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Book Now'),
              ),
            )
          : Column(
              children: _myBookings.map((booking) => _buildBookingCard(booking)).toList(),
            ),
    );
  }

  Widget _buildBookingCard(models.Booking booking) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(booking.status).withOpacity(0.2),
          child: Icon(
            _getStatusIcon(booking.status),
            color: _getStatusColor(booking.status),
          ),
        ),
        title: Text(
          booking.suitType,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${_formatDate(booking.bookingDate)} • \$${booking.charges.toStringAsFixed(2)}'),
        trailing: Chip(
          label: Text(booking.status.toUpperCase()),
          backgroundColor: _getStatusColor(booking.status).withOpacity(0.2),
        ),
      ),
    );
  }

  Widget _buildMeasurementsSection() {
    return _buildSection(
      title: 'My Measurements',
      icon: Icons.straighten,
      child: _customerEmail == null
          ? _buildEmptyState('Email required', 'Please provide your email', Icons.email)
          : FutureBuilder<models.Measurement?>(
              future: _db.getMeasurementByCustomer(_customerEmail!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data == null) {
                  return _buildEmptyState(
                    'No measurements',
                    'Add your measurements',
                    Icons.straighten,
                    actionButton: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MeasurementsScreen(
                              customerName: _customerName,
                              customerEmail: _customerEmail,
                              customerPhone: _customerPhone,
                            ),
                          ),
                        );
                        if (result == true) {
                          _loadData();
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Measurements'),
                    ),
                  );
                }
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  child: MeasurementDummy(
                    measurement: snapshot.data,
                    isEditable: false,
                  ),
                );
              },
            ),
    );
  }

  Widget _buildPickupRequestsSection() {
    return _buildSection(
      title: 'Pickup Requests',
      icon: Icons.local_shipping,
      child: _myPickupRequests.isEmpty
          ? _buildEmptyState(
              'No pickup requests',
              'Request a pickup',
              Icons.local_shipping,
              actionButton: ElevatedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PickupRequestScreen(
                        customerName: _customerName,
                        customerEmail: _customerEmail,
                        customerPhone: _customerPhone,
                      ),
                    ),
                  );
                  if (result == true) {
                    _loadData();
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Request Pickup'),
              ),
            )
          : Column(
              children: _myPickupRequests.map((request) => _buildPickupCard(request)).toList(),
            ),
    );
  }

  Widget _buildPickupCard(models.PickupRequest request) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(request.status).withOpacity(0.2),
          child: Icon(
            _getStatusIcon(request.status),
            color: _getStatusColor(request.status),
          ),
        ),
        title: Text(
          request.requestType == 'sewing_request' ? 'Sewing Request' : 'Manual Pickup',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${_formatDate(request.requestedDate)} • \$${request.charges.toStringAsFixed(2)}'),
        trailing: Chip(
          label: Text(request.status.toUpperCase()),
          backgroundColor: _getStatusColor(request.status).withOpacity(0.2),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.teal),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon, {Widget? actionButton}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey[600]),
          ),
          if (actionButton != null) ...[
            const SizedBox(height: 24),
            actionButton,
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending;
      case 'approved':
      case 'accepted':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'completed':
        return Icons.done_all;
      default:
        return Icons.help;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}


import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cached_network_image/cached_network_image.dart';
import '../database_helper.dart';
import '../models/tailor.dart' as models;
import '../models/design.dart' as models;
import '../models/complaint.dart' as models;
import '../models/booking.dart' as models;
import '../models/measurement.dart' as models;
import '../models/pickup_request.dart' as models;
import 'tailor_bookings_screen.dart';
import 'tailor_measurements_tab.dart';
import 'tailor_pickup_requests_tab.dart';
import '../widgets/measurement_dummy.dart';
import '../services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EnhancedTailorDashboard extends StatefulWidget {
  const EnhancedTailorDashboard({super.key});

  @override
  State<EnhancedTailorDashboard> createState() => _EnhancedTailorDashboardState();
}

class _EnhancedTailorDashboardState extends State<EnhancedTailorDashboard>
    with SingleTickerProviderStateMixin {
  final AppDatabase _db = DatabaseHelper.instance.database;
  final AuthService _authService = AuthService();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  models.Tailor? _tailor;
  List<models.Design> _designs = [];
  List<models.Complaint> _complaints = [];
  List<models.Booking> _bookings = [];
  List<models.PickupRequest> _pickupRequests = [];
  bool _isLoading = true;

  // Enhanced profile fields
  String _phone = '';
  String _email = '';
  String _whatsappNumber = '';
  String _gmailId = '';
  String _shopLocation = 'Grace Tailor Shop, Pindi Saidpur';
  String _shopHours = 'Mon-Sat: 9 AM - 7 PM';
  double _rating = 4.8;
  int _totalReviews = 127;
  List<Map<String, dynamic>> _reviews = [];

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
    _loadData();
    _loadUserInfo();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadUserInfo() async {
    final user = _authService.currentUser;
    if (user != null) {
      setState(() {
        _email = user.email ?? '';
      });
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final tailor = await _db.getTailor();
      final designs = await _db.getAllDesigns();
      final complaints = await _db.getAllComplaints();
      final bookings = await _db.getAllBookings();
      final pickupRequests = await _db.getAllPickupRequests();

      // Load profile data from Firestore if available
      if (tailor != null) {
        final user = _authService.currentUser;
        if (user != null) {
          final userData = await _authService.getUserData(user.uid);
          if (userData != null) {
            _phone = userData['phone'] as String? ?? '';
            _whatsappNumber = userData['whatsappNumber'] as String? ?? '';
            _gmailId = userData['gmailId'] as String? ?? '';
            _shopLocation = userData['shopLocation'] as String? ?? 'Grace Tailor Shop, Pindi Saidpur';
            _shopHours = userData['shopHours'] as String? ?? 'Mon-Sat: 9 AM - 7 PM';
            _rating = (userData['rating'] as num?)?.toDouble() ?? 4.8;
            _totalReviews = userData['totalReviews'] as int? ?? 127;
            _reviews = (userData['reviews'] as List?)?.cast<Map<String, dynamic>>() ?? [];
          }
        }
      }

      setState(() {
        _tailor = tailor;
        _designs = designs;
        _complaints = complaints;
        _bookings = bookings;
        _pickupRequests = pickupRequests;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() => _isLoading = false);
    }
  }

  // Optimized refresh methods - only update specific data without full reload
  Future<void> _refreshDesigns() async {
    final designs = await _db.getAllDesigns();
    setState(() => _designs = designs);
  }

  Future<void> _refreshBookings() async {
    final bookings = await _db.getAllBookings();
    setState(() => _bookings = bookings);
  }

  Future<void> _refreshMeasurements() async {
    // Measurements are loaded on demand, no need to refresh
  }

  Future<void> _refreshPickupRequests() async {
    final pickupRequests = await _db.getAllPickupRequests();
    setState(() => _pickupRequests = pickupRequests);
  }

  Future<void> _refreshComplaints() async {
    final complaints = await _db.getAllComplaints();
    setState(() => _complaints = complaints);
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: _tailor?.name ?? '');
    final descController = TextEditingController(text: _tailor?.description ?? '');
    final phoneController = TextEditingController(text: _phone);
    final whatsappController = TextEditingController(text: _whatsappNumber);
    final gmailController = TextEditingController(text: _gmailId);
    final locationController = TextEditingController(text: _shopLocation);
    final hoursController = TextEditingController(text: _shopHours);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Edit Profile',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 24),
                    _buildEditField('Name', nameController, Icons.person),
                    const SizedBox(height: 16),
                    _buildEditField('Description', descController, Icons.description, maxLines: 3),
                    const SizedBox(height: 16),
                    _buildEditField('Phone', phoneController, Icons.phone),
                    const SizedBox(height: 16),
                    _buildEditField('WhatsApp Number', whatsappController, Icons.chat),
                    const SizedBox(height: 16),
                    _buildEditField('Gmail ID', gmailController, Icons.email),
                    const SizedBox(height: 16),
                    _buildEditField('Shop Location', locationController, Icons.location_on),
                    const SizedBox(height: 16),
                    _buildEditField('Shop Hours', hoursController, Icons.access_time),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () async {
                        final tailor = models.Tailor(
                          name: nameController.text.trim(),
                          photo: _tailor?.photo,
                          description: descController.text.trim(),
                        );
                        await _db.insertOrUpdateTailor(tailor);

                        // Update Firestore with additional info
                        final user = _authService.currentUser;
                        if (user != null) {
                          await _authService.updateUserData(user.uid, {
                            'phone': phoneController.text.trim(),
                            'whatsappNumber': whatsappController.text.trim(),
                            'gmailId': gmailController.text.trim(),
                            'shopLocation': locationController.text.trim(),
                            'shopHours': hoursController.text.trim(),
                          });
                        }

                        setState(() {
                          _phone = phoneController.text.trim();
                          _whatsappNumber = whatsappController.text.trim();
                          _gmailId = gmailController.text.trim();
                          _shopLocation = locationController.text.trim();
                          _shopHours = hoursController.text.trim();
                        });
                        final updatedTailor = await _db.getTailor();
                        setState(() => _tailor = updatedTailor);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Save Changes'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider? _getProfileImage() {
    if (_tailor?.photo == null || _tailor!.photo!.isEmpty) {
      return null;
    }
    
    try {
      final photo = _tailor!.photo!;
      if (photo.startsWith('data:')) {
        final parts = photo.split(',');
        if (parts.length > 1) {
          final base64String = parts[1];
          final bytes = base64Decode(base64String);
          return MemoryImage(bytes);
        }
      } else if (photo.startsWith('http://') || photo.startsWith('https://')) {
        return CachedNetworkImageProvider(photo);
      }
    } catch (e) {
      print('Error loading profile image: $e');
      return null;
    }
    
    return null;
  }

  Widget _buildDesignImage(String? photo) {
    if (photo == null || photo.isEmpty) {
      return Container(
        color: Colors.grey[200],
        child: const Icon(Icons.image, size: 50),
      );
    }
    
    try {
      if (photo.startsWith('data:')) {
        final parts = photo.split(',');
        if (parts.length > 1) {
          final base64String = parts[1];
          final bytes = base64Decode(base64String);
          return Image.memory(
            bytes,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[200],
                child: const Icon(Icons.image, size: 50),
              );
            },
          );
        }
      } else if (photo.startsWith('http://') || photo.startsWith('https://')) {
        return CachedNetworkImage(
          imageUrl: photo,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: Colors.grey[200],
            child: const Center(child: CircularProgressIndicator()),
          ),
          errorWidget: (context, url, error) => Container(
            color: Colors.grey[200],
            child: const Icon(Icons.image, size: 50),
          ),
        );
      }
    } catch (e) {
      print('Error loading design image: $e');
    }
    
    return Container(
      color: Colors.grey[200],
      child: const Icon(Icons.image, size: 50),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller, IconData icon,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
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
              backgroundColor: Theme.of(context).colorScheme.primary,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Grace Tailor Studio',
                  style: TextStyle(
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

            // Profile Section
            SliverToBoxAdapter(
              child: _buildProfileSection(),
            ),

            // Quick Stats
            SliverToBoxAdapter(
              child: _buildQuickStats(),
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

            // Complaints Section
            SliverToBoxAdapter(
              child: _buildComplaintsSection(),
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

  Widget _buildProfileSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Profile Card
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Opacity(opacity: value, child: child),
              );
            },
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Profile Picture
                    Hero(
                      tag: 'profile_picture',
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                        backgroundImage: _getProfileImage(),
                        child: _tailor?.photo == null || _tailor!.photo!.isEmpty
                            ? Icon(
                                Icons.person,
                                size: 60,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _tailor?.name ?? 'Tailor Name',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Rating
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '$_rating',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '($_totalReviews reviews)',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Description
                    if (_tailor?.description != null && _tailor!.description!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _tailor!.description!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    // Contact Info Cards
                    _buildInfoCard(
                      icon: Icons.phone,
                      title: 'Phone',
                      value: _phone.isEmpty ? 'Not set' : _phone,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.email,
                      title: 'Email',
                      value: _email.isEmpty ? 'Not set' : _email,
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.chat,
                      title: 'WhatsApp',
                      value: _whatsappNumber.isEmpty ? 'Not set' : _whatsappNumber,
                      color: const Color(0xFF25D366),
                      onTap: _whatsappNumber.isNotEmpty
                          ? () {
                              // Open WhatsApp - remove all non-numeric characters
                              final cleanNumber = _whatsappNumber.replaceAll(RegExp(r'[^0-9]'), '');
                              final url = 'https://wa.me/$cleanNumber';
                              if (kIsWeb) {
                                html.window.open(url, '_blank');
                              }
                            }
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.mark_email_read,
                      title: 'Gmail',
                      value: _gmailId.isEmpty ? 'Not set' : _gmailId,
                      color: Colors.red,
                      onTap: _gmailId.isNotEmpty
                          ? () {
                              // Open Gmail
                              final url = 'mailto:$_gmailId';
                              if (kIsWeb) {
                                // ignore: undefined_prefixed_name
                                html.window.open(url, '_blank');
                              }
                            }
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.location_on,
                      title: 'Shop Location',
                      value: _shopLocation.isEmpty ? 'Not set' : _shopLocation,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    // Map View
                    if (_shopLocation.isNotEmpty)
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Container(
                          height: 250,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: _buildMapView(),
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.access_time,
                      title: 'Shop Hours',
                      value: _shopHours,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 24),
                    // Edit Button
                    ElevatedButton.icon(
                      onPressed: _showEditProfileDialog,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Profile'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Reviews Section
          if (_reviews.isNotEmpty) _buildReviewsSection(),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    VoidCallback? onTap,
  }) {
    Widget content = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(Icons.open_in_new, color: color, size: 20),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: content,
      );
    }

    return content;
  }

  Widget _buildReviewsSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Reviews',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...(_reviews.take(3).map((review) => _buildReviewItem(review))),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    final customerName = review['customerName'] as String? ?? 'Anonymous';
    final initial = customerName.isNotEmpty ? customerName[0].toUpperCase() : 'A';
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            child: Text(initial),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        customerName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...List.generate(5, (index) {
                      final rating = (review['rating'] as num?)?.toDouble() ?? 5.0;
                      return Icon(
                        Icons.star,
                        size: 14,
                        color: index < rating ? Colors.amber : Colors.grey[300],
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  review['comment'] as String? ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Bookings',
              _bookings.length.toString(),
              Icons.event,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Designs',
              _designs.length.toString(),
              Icons.design_services,
              Colors.purple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Complaints',
              _complaints.length.toString(),
              Icons.message,
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      builder: (context, animValue, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * animValue),
          child: Opacity(opacity: animValue, child: child),
        );
      },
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
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesignsSection() {
    return _buildSection(
      title: 'My Designs',
      icon: Icons.design_services,
      actionButton: IconButton(
        icon: const Icon(Icons.add_circle),
        color: Theme.of(context).colorScheme.primary,
        onPressed: _showAddDesignDialog,
        tooltip: 'Add New Design',
      ),
      child: _designs.isEmpty
          ? _buildEmptyState('No designs yet', 'Add your first design!', Icons.design_services)
          : SizedBox(
              height: 200,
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
        width: 160,
        margin: const EdgeInsets.only(right: 16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: _buildDesignImage(design.photo),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: PopupMenuButton<String>(
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.more_vert, size: 16),
                        ),
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showEditDesignDialog(design);
                          } else if (value == 'delete') {
                            _showDeleteDesignDialog(design);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: Text('Edit')),
                          const PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  ],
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
                    Text(
                      '\$${design.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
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
      title: 'Recent Bookings',
      icon: Icons.event,
      actionButton: IconButton(
        icon: const Icon(Icons.add_circle),
        color: Theme.of(context).colorScheme.primary,
        onPressed: _showAddBookingDialog,
        tooltip: 'Add New Booking',
      ),
      child: _bookings.isEmpty
          ? _buildEmptyState('No bookings yet', 'Bookings will appear here', Icons.event)
          : Column(
              children: _bookings.take(5).map((booking) => _buildBookingCard(booking)).toList(),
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
        subtitle: Text('${booking.customerName} • ${_formatDate(booking.bookingDate)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(booking.status.toUpperCase()),
              backgroundColor: _getStatusColor(booking.status).withOpacity(0.2),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditBookingDialog(booking);
                } else if (value == 'delete') {
                  _showDeleteBookingDialog(booking);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
        onTap: () {
          _showEditBookingDialog(booking);
        },
      ),
    );
  }

  Widget _buildMeasurementsSection() {
    return _buildSection(
      title: 'Customer Measurements',
      icon: Icons.straighten,
      actionButton: IconButton(
        icon: const Icon(Icons.add_circle),
        color: Theme.of(context).colorScheme.primary,
        onPressed: _showAddMeasurementDialog,
        tooltip: 'Add New Measurement',
      ),
      child: _buildMeasurementsContent(),
    );
  }

  Widget _buildMeasurementsContent() {
    return FutureBuilder<List<models.Measurement>>(
      future: _db.getAllMeasurements(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState(
            'No measurements found',
            'Customer measurements will appear here',
            Icons.straighten,
          );
        }

        final measurements = snapshot.data!;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: measurements.take(5).map((measurement) {
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  child: Icon(
                    Icons.person,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: Text(
                  measurement.customerName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(measurement.customerEmail),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showEditMeasurementDialog(measurement),
                      tooltip: 'Edit',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _showDeleteMeasurementDialog(measurement),
                      tooltip: 'Delete',
                    ),
                  ],
                ),
                onTap: () {
                  // Show measurement details
                  _showMeasurementDetails(measurement);
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  void _showMeasurementDetails(models.Measurement measurement) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      measurement.customerName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: MeasurementDummy(
                  measurement: measurement,
                  isEditable: true,
                  onMeasurementUpdated: (updated) async {
                    await _db.insertOrUpdateMeasurement(updated);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickupRequestsSection() {
    return _buildSection(
      title: 'Pickup Requests',
      icon: Icons.local_shipping,
      actionButton: IconButton(
        icon: const Icon(Icons.add_circle),
        color: Theme.of(context).colorScheme.primary,
        onPressed: _showAddPickupRequestDialog,
        tooltip: 'Add New Pickup Request',
      ),
      child: _buildPickupRequestsContent(),
    );
  }

  Widget _buildPickupRequestsContent() {
    if (_pickupRequests.isEmpty) {
      return _buildEmptyState(
        'No pickup requests',
        'Pickup requests will appear here',
        Icons.local_shipping,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: _pickupRequests.take(5).map((request) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getRequestStatusColor(request.status).withOpacity(0.2),
              child: Icon(
                Icons.local_shipping,
                color: _getRequestStatusColor(request.status),
              ),
            ),
            title: Text(
              request.customerName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${request.pickupAddress} • ${_formatDate(request.requestedDate)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Chip(
                  label: Text(
                    request.status.toUpperCase(),
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: _getRequestStatusColor(request.status).withOpacity(0.2),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditPickupRequestDialog(request);
                    } else if (value == 'delete') {
                      _showDeletePickupRequestDialog(request);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            onTap: () {
              _showEditPickupRequestDialog(request);
            },
          ),
        );
      }).toList(),
    );
  }

  Color _getRequestStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildComplaintsSection() {
    return _buildSection(
      title: 'Customer Complaints',
      icon: Icons.message,
      actionButton: IconButton(
        icon: const Icon(Icons.add_circle),
        color: Theme.of(context).colorScheme.primary,
        onPressed: _showAddComplaintDialog,
        tooltip: 'Add New Complaint',
      ),
      child: _complaints.isEmpty
          ? _buildEmptyState('No complaints', 'All good!', Icons.check_circle)
          : Column(
              children: _complaints.take(5).map((complaint) => _buildComplaintCard(complaint)).toList(),
            ),
    );
  }

  Widget _buildComplaintCard(models.Complaint complaint) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: complaint.isResolved
              ? Colors.green.withOpacity(0.2)
              : Colors.orange.withOpacity(0.2),
          child: Icon(
            complaint.isResolved ? Icons.check : Icons.warning,
            color: complaint.isResolved ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(
          complaint.customerName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(complaint.message, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(complaint.isResolved ? 'Resolved' : 'Pending'),
              backgroundColor: complaint.isResolved
                  ? Colors.green.withOpacity(0.2)
                  : Colors.orange.withOpacity(0.2),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'reply') {
                  _showReplyComplaintDialog(complaint);
                } else if (value == 'resolve') {
                  _toggleComplaintResolution(complaint);
                } else if (value == 'edit') {
                  _showEditComplaintDialog(complaint);
                } else if (value == 'delete') {
                  _showDeleteComplaintDialog(complaint);
                }
              },
              itemBuilder: (context) => [
                if (!complaint.isResolved) const PopupMenuItem(value: 'reply', child: Text('Reply')),
                if (!complaint.isResolved) const PopupMenuItem(value: 'resolve', child: Text('Mark Resolved')),
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Message: ${complaint.message}'),
                if (complaint.reply != null && complaint.reply!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Your Reply: ${complaint.reply}'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? actionButton,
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
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (actionButton != null) actionButton,
              ],
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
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
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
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
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'completed':
        return Icons.done_all;
      default:
        return Icons.help;
    }
  }

  // Design CRUD Dialogs
  void _showAddDesignDialog() {
    final titleController = TextEditingController();
    final priceController = TextEditingController();
    final photoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Design'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: photoController,
                decoration: const InputDecoration(labelText: 'Photo URL (optional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final price = double.tryParse(priceController.text);
              if (titleController.text.isNotEmpty && price != null) {
                final design = models.Design(
                  title: titleController.text,
                  price: price,
                  photo: photoController.text.isEmpty ? null : photoController.text,
                );
                await _db.insertDesign(design);
                _refreshDesigns();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditDesignDialog(models.Design design) {
    final titleController = TextEditingController(text: design.title);
    final priceController = TextEditingController(text: design.price.toString());
    final photoController = TextEditingController(text: design.photo ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Design'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: photoController,
                decoration: const InputDecoration(labelText: 'Photo URL (optional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final price = double.tryParse(priceController.text);
              if (titleController.text.isNotEmpty && price != null) {
                final updatedDesign = design.copyWith(
                  title: titleController.text,
                  price: price,
                  photo: photoController.text.isEmpty ? null : photoController.text,
                );
                await _db.updateDesign(updatedDesign);
                _refreshDesigns();
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDesignDialog(models.Design design) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Design'),
        content: Text('Are you sure you want to delete "${design.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (design.id != null) {
                await _db.deleteDesign(design.id!);
                _refreshDesigns();
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Booking CRUD Dialogs
  void _showAddBookingDialog() {
    final customerNameController = TextEditingController();
    final customerEmailController = TextEditingController();
    final customerPhoneController = TextEditingController();
    final suitTypeController = TextEditingController();
    final chargesController = TextEditingController();
    final instructionsController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    String selectedTimeSlot = '09:00-11:00';
    bool isUrgent = false;
    String selectedStatus = 'pending';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add New Booking'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: customerNameController,
                  decoration: const InputDecoration(labelText: 'Customer Name'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: customerEmailController,
                  decoration: const InputDecoration(labelText: 'Customer Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: customerPhoneController,
                  decoration: const InputDecoration(labelText: 'Customer Phone'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: suitTypeController,
                  decoration: const InputDecoration(labelText: 'Suit Type'),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text('Date: ${_formatDate(selectedDate)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedTimeSlot,
                  decoration: const InputDecoration(labelText: 'Time Slot'),
                  items: ['09:00-11:00', '11:00-13:00', '13:00-15:00', '15:00-17:00']
                      .map((slot) => DropdownMenuItem(value: slot, child: Text(slot)))
                      .toList(),
                  onChanged: (value) => setState(() => selectedTimeSlot = value!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: chargesController,
                  decoration: const InputDecoration(labelText: 'Charges'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: instructionsController,
                  decoration: const InputDecoration(labelText: 'Special Instructions (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  title: const Text('Urgent'),
                  value: isUrgent,
                  onChanged: (value) => setState(() => isUrgent = value ?? false),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['pending', 'approved', 'rejected', 'completed']
                      .map((status) => DropdownMenuItem(value: status, child: Text(status.toUpperCase())))
                      .toList(),
                  onChanged: (value) => setState(() => selectedStatus = value!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (customerNameController.text.isNotEmpty &&
                    customerEmailController.text.isNotEmpty &&
                    customerPhoneController.text.isNotEmpty &&
                    suitTypeController.text.isNotEmpty) {
                  final charges = double.tryParse(chargesController.text) ?? 0.0;
                  final booking = models.Booking(
                    customerName: customerNameController.text,
                    customerEmail: customerEmailController.text,
                    customerPhone: customerPhoneController.text,
                    bookingDate: selectedDate,
                    timeSlot: selectedTimeSlot,
                    suitType: suitTypeController.text,
                    isUrgent: isUrgent,
                    charges: charges,
                    specialInstructions: instructionsController.text.isEmpty
                        ? null
                        : instructionsController.text,
                    status: selectedStatus,
                  );
                  await _db.insertBooking(booking);
                  _refreshBookings();
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditBookingDialog(models.Booking booking) {
    final customerNameController = TextEditingController(text: booking.customerName);
    final customerEmailController = TextEditingController(text: booking.customerEmail);
    final customerPhoneController = TextEditingController(text: booking.customerPhone);
    final suitTypeController = TextEditingController(text: booking.suitType);
    final chargesController = TextEditingController(text: booking.charges.toString());
    final instructionsController = TextEditingController(text: booking.specialInstructions ?? '');
    final notesController = TextEditingController(text: booking.tailorNotes ?? '');
    DateTime selectedDate = booking.bookingDate;
    String selectedTimeSlot = booking.timeSlot;
    bool isUrgent = booking.isUrgent;
    String selectedStatus = booking.status;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Booking'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: customerNameController,
                  decoration: const InputDecoration(labelText: 'Customer Name'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: customerEmailController,
                  decoration: const InputDecoration(labelText: 'Customer Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: customerPhoneController,
                  decoration: const InputDecoration(labelText: 'Customer Phone'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: suitTypeController,
                  decoration: const InputDecoration(labelText: 'Suit Type'),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text('Date: ${_formatDate(selectedDate)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedTimeSlot,
                  decoration: const InputDecoration(labelText: 'Time Slot'),
                  items: ['09:00-11:00', '11:00-13:00', '13:00-15:00', '15:00-17:00']
                      .map((slot) => DropdownMenuItem(value: slot, child: Text(slot)))
                      .toList(),
                  onChanged: (value) => setState(() => selectedTimeSlot = value!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: chargesController,
                  decoration: const InputDecoration(labelText: 'Charges'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: instructionsController,
                  decoration: const InputDecoration(labelText: 'Special Instructions (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(labelText: 'Tailor Notes (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  title: const Text('Urgent'),
                  value: isUrgent,
                  onChanged: (value) => setState(() => isUrgent = value ?? false),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['pending', 'approved', 'rejected', 'completed']
                      .map((status) => DropdownMenuItem(value: status, child: Text(status.toUpperCase())))
                      .toList(),
                  onChanged: (value) => setState(() => selectedStatus = value!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (customerNameController.text.isNotEmpty &&
                    customerEmailController.text.isNotEmpty &&
                    customerPhoneController.text.isNotEmpty &&
                    suitTypeController.text.isNotEmpty) {
                  final charges = double.tryParse(chargesController.text) ?? 0.0;
                  final updatedBooking = booking.copyWith(
                    customerName: customerNameController.text,
                    customerEmail: customerEmailController.text,
                    customerPhone: customerPhoneController.text,
                    bookingDate: selectedDate,
                    timeSlot: selectedTimeSlot,
                    suitType: suitTypeController.text,
                    isUrgent: isUrgent,
                    charges: charges,
                    specialInstructions: instructionsController.text.isEmpty
                        ? null
                        : instructionsController.text,
                    tailorNotes: notesController.text.isEmpty ? null : notesController.text,
                    status: selectedStatus,
                  );
                  await _db.updateBooking(updatedBooking);
                  _refreshBookings();
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteBookingDialog(models.Booking booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Booking'),
        content: Text('Are you sure you want to delete booking for "${booking.customerName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (booking.id != null) {
                await _db.deleteBooking(booking.id!);
                _refreshBookings();
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Measurement CRUD Dialogs
  void _showAddMeasurementDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Measurement'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Customer Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Customer Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Customer Phone'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty &&
                  emailController.text.isNotEmpty &&
                  phoneController.text.isNotEmpty) {
                final measurement = models.Measurement(
                  customerName: nameController.text,
                  customerEmail: emailController.text,
                  customerPhone: phoneController.text,
                  notes: notesController.text.isEmpty ? null : notesController.text,
                );
                await _db.insertOrUpdateMeasurement(measurement);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditMeasurementDialog(models.Measurement measurement) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'Edit Measurement - ${measurement.customerName}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      await _db.insertOrUpdateMeasurement(measurement);
                      Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: MeasurementDummy(
                  measurement: measurement,
                  isEditable: true,
                  onMeasurementUpdated: (updated) async {
                    await _db.insertOrUpdateMeasurement(updated);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteMeasurementDialog(models.Measurement measurement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Measurement'),
        content: Text('Are you sure you want to delete measurement for "${measurement.customerName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (measurement.id != null) {
                // Note: We need to add deleteMeasurement method to database_helper.dart
                // For now, we'll use a workaround
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Delete measurement functionality needs to be added to database helper')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Pickup Request CRUD Dialogs
  void _showAddPickupRequestDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    final chargesController = TextEditingController();
    final notesController = TextEditingController();
    final trackingController = TextEditingController();
    final courierController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    String selectedType = 'manual';
    String selectedStatus = 'pending';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add New Pickup Request'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Customer Name'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Customer Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Customer Phone'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Request Type'),
                  items: ['manual', 'sewing_request']
                      .map((type) => DropdownMenuItem(value: type, child: Text(type.toUpperCase())))
                      .toList(),
                  onChanged: (value) => setState(() => selectedType = value!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Pickup Address'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text('Requested Date: ${_formatDate(selectedDate)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: chargesController,
                  decoration: const InputDecoration(labelText: 'Charges'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: trackingController,
                  decoration: const InputDecoration(labelText: 'Tracking Number (optional)'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: courierController,
                  decoration: const InputDecoration(labelText: 'Courier Name (optional)'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(labelText: 'Notes (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['pending', 'accepted', 'completed', 'rejected']
                      .map((status) => DropdownMenuItem(value: status, child: Text(status.toUpperCase())))
                      .toList(),
                  onChanged: (value) => setState(() => selectedStatus = value!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty &&
                    emailController.text.isNotEmpty &&
                    phoneController.text.isNotEmpty &&
                    addressController.text.isNotEmpty) {
                  final charges = double.tryParse(chargesController.text) ?? 0.0;
                  final request = models.PickupRequest(
                    customerName: nameController.text,
                    customerEmail: emailController.text,
                    customerPhone: phoneController.text,
                    requestType: selectedType,
                    pickupAddress: addressController.text,
                    charges: charges,
                    requestedDate: selectedDate,
                    status: selectedStatus,
                    trackingNumber: trackingController.text.isEmpty ? null : trackingController.text,
                    courierName: courierController.text.isEmpty ? null : courierController.text,
                    notes: notesController.text.isEmpty ? null : notesController.text,
                  );
                  await _db.insertPickupRequest(request);
                  _refreshPickupRequests();
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditPickupRequestDialog(models.PickupRequest request) {
    final nameController = TextEditingController(text: request.customerName);
    final emailController = TextEditingController(text: request.customerEmail);
    final phoneController = TextEditingController(text: request.customerPhone);
    final addressController = TextEditingController(text: request.pickupAddress);
    final chargesController = TextEditingController(text: request.charges.toString());
    final notesController = TextEditingController(text: request.notes ?? '');
    final trackingController = TextEditingController(text: request.trackingNumber ?? '');
    final courierController = TextEditingController(text: request.courierName ?? '');
    DateTime selectedDate = request.requestedDate;
    String selectedType = request.requestType;
    String selectedStatus = request.status;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Pickup Request'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Customer Name'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Customer Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Customer Phone'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Request Type'),
                  items: ['manual', 'sewing_request']
                      .map((type) => DropdownMenuItem(value: type, child: Text(type.toUpperCase())))
                      .toList(),
                  onChanged: (value) => setState(() => selectedType = value!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Pickup Address'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text('Requested Date: ${_formatDate(selectedDate)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: chargesController,
                  decoration: const InputDecoration(labelText: 'Charges'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: trackingController,
                  decoration: const InputDecoration(labelText: 'Tracking Number (optional)'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: courierController,
                  decoration: const InputDecoration(labelText: 'Courier Name (optional)'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(labelText: 'Notes (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['pending', 'accepted', 'completed', 'rejected']
                      .map((status) => DropdownMenuItem(value: status, child: Text(status.toUpperCase())))
                      .toList(),
                  onChanged: (value) => setState(() => selectedStatus = value!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty &&
                    emailController.text.isNotEmpty &&
                    phoneController.text.isNotEmpty &&
                    addressController.text.isNotEmpty) {
                  final charges = double.tryParse(chargesController.text) ?? 0.0;
                  final updatedRequest = request.copyWith(
                    customerName: nameController.text,
                    customerEmail: emailController.text,
                    customerPhone: phoneController.text,
                    requestType: selectedType,
                    pickupAddress: addressController.text,
                    charges: charges,
                    requestedDate: selectedDate,
                    status: selectedStatus,
                    trackingNumber: trackingController.text.isEmpty ? null : trackingController.text,
                    courierName: courierController.text.isEmpty ? null : courierController.text,
                    notes: notesController.text.isEmpty ? null : notesController.text,
                  );
                  await _db.updatePickupRequest(updatedRequest);
                  _refreshPickupRequests();
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeletePickupRequestDialog(models.PickupRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Pickup Request'),
        content: Text('Are you sure you want to delete pickup request for "${request.customerName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (request.id != null) {
                await _db.deletePickupRequest(request.id!);
                _refreshPickupRequests();
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Complaint CRUD Dialogs
  void _showAddComplaintDialog() {
    final nameController = TextEditingController();
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Complaint'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Customer Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: messageController,
                decoration: const InputDecoration(labelText: 'Complaint Message'),
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && messageController.text.isNotEmpty) {
                final complaint = models.Complaint(
                  customerName: nameController.text,
                  message: messageController.text,
                );
                await _db.insertComplaint(complaint);
                _refreshComplaints();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditComplaintDialog(models.Complaint complaint) {
    final nameController = TextEditingController(text: complaint.customerName);
    final messageController = TextEditingController(text: complaint.message);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Complaint'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Customer Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: messageController,
                decoration: const InputDecoration(labelText: 'Complaint Message'),
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && messageController.text.isNotEmpty) {
                final updatedComplaint = complaint.copyWith(
                  customerName: nameController.text,
                  message: messageController.text,
                );
                await _db.updateComplaint(updatedComplaint);
                _refreshComplaints();
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showReplyComplaintDialog(models.Complaint complaint) {
    final replyController = TextEditingController(text: complaint.reply ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reply to Complaint'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('From: ${complaint.customerName}'),
              const SizedBox(height: 16),
              Text('Message: ${complaint.message}'),
              const SizedBox(height: 16),
              TextField(
                controller: replyController,
                decoration: const InputDecoration(labelText: 'Your Reply'),
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updatedComplaint = complaint.copyWith(
                reply: replyController.text.isEmpty ? null : replyController.text,
              );
              await _db.updateComplaint(updatedComplaint);
              _refreshComplaints();
              Navigator.pop(context);
            },
            child: const Text('Send Reply'),
          ),
        ],
      ),
    );
  }

  void _toggleComplaintResolution(models.Complaint complaint) {
    final updatedComplaint = complaint.copyWith(isResolved: !complaint.isResolved);
    _db.updateComplaint(updatedComplaint).then((_) {
      _refreshComplaints();
    });
  }

  void _showDeleteComplaintDialog(models.Complaint complaint) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Complaint'),
        content: Text('Are you sure you want to delete complaint from "${complaint.customerName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (complaint.id != null) {
                await _db.deleteComplaint(complaint.id!);
                _refreshComplaints();
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildMapView() {
    // Encode the location for URL
    final encodedLocation = Uri.encodeComponent(_shopLocation);
    final mapSearchUrl = 'https://www.google.com/maps/search/?api=1&query=$encodedLocation';
    
    // Create a clickable map preview that opens Google Maps
    return InkWell(
      onTap: () {
        if (kIsWeb) {
          html.window.open(mapSearchUrl, '_blank');
        }
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue[50]!, Colors.blue[100]!],
          ),
        ),
        child: Stack(
          children: [
            // Map-like background pattern
            Positioned.fill(
              child: CustomPaint(
                painter: _MapPatternPainter(),
              ),
            ),
            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(Icons.location_on, size: 48, color: Colors.blue[700]),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      _shopLocation,
                      style: TextStyle(
                        color: Colors.blue[900],
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.blue[700],
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.map, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Open in Google Maps',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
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
    );
  }
}

// Custom painter for map-like pattern
class _MapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue[100]!.withOpacity(0.3)
      ..strokeWidth = 1.5;

    // Draw grid lines
    for (double i = 0; i < size.width; i += 30) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }
    for (double i = 0; i < size.height; i += 30) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


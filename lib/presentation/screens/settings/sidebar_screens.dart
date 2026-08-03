import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../bloc/navigation/navigation_cubit.dart';
import '../../bloc/theme/theme_cubit.dart';

// Helper widget for Screen Header AppBars to maintain design consistency
class SidebarScreenAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const SidebarScreenAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: Center(
          child: GestureDetector(
            onTap: () => context.read<NavigationCubit>().goBack(),
            child: Container(
              width: 38.0,
              height: 38.0,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 20),
            ),
          ),
        ),
      ),
      title: Text(
        title,
        style: AppTextStyles.h2.copyWith(fontSize: 18.0),
      ),
      centerTitle: true,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// ----------------------------------------------------
// 1. EDIT PROFILE SCREEN
// ----------------------------------------------------
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _jobController;
  late TextEditingController _heightController;
  String _relationshipGoal = 'Serious relationship';

  final List<String> _photos = [
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=500&auto=format&fit=crop&q=80',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500&auto=format&fit=crop&q=80',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'Kawsar');
    _bioController = TextEditingController(text: 'Building products by day, planning my next trek by night. Looking for someone equally driven and curious.');
    _jobController = TextEditingController(text: 'Product Designer');
    _heightController = TextEditingController(text: "5'6\" (168cm)");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _jobController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: AppColors.accentGreen,
        ),
      );
      context.read<NavigationCubit>().goBack();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: const SidebarScreenAppBar(title: 'Edit Profile'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photos grid section
                Text(
                  'PHOTOS (UP TO 6)',
                  style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary),
                ),
                const SizedBox(height: 10.0),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10.0,
                    mainAxisSpacing: 10.0,
                    childAspectRatio: 0.8,
                  ),
                  itemBuilder: (context, index) {
                    if (index < _photos.length) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: CachedNetworkImage(
                              imageUrl: _photos[index],
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4.0,
                            right: 4.0,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _photos.removeAt(index);
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(4.0),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 14.0),
                              ),
                            ),
                          ),
                        ],
                      );
                    } else {
                      return GestureDetector(
                        onTap: () {
                          // Simulate adding a photo
                          setState(() {
                            _photos.add('https://images.unsplash.com/photo-1517841905240-472988babdf9?w=500&auto=format&fit=crop&q=80');
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.bgCard,
                            border: Border.all(
                              color: AppColors.brandPrimary.withValues(alpha: 0.4),
                              style: BorderStyle.solid,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: const Center(
                            child: Icon(Icons.add, color: AppColors.brandPrimary, size: 28.0),
                          ),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 24.0),

                // Form fields
                _buildFieldTitle('YOUR FIRST NAME'),
                TextFormField(
                  controller: _nameController,
                  decoration: _buildInputDecoration('Enter first name'),
                  validator: (val) => val == null || val.isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: 18.0),

                _buildFieldTitle('BIO'),
                TextFormField(
                  controller: _bioController,
                  maxLines: 4,
                  decoration: _buildInputDecoration('Write a short bio about yourself...'),
                  validator: (val) => val == null || val.isEmpty ? 'Bio is required' : null,
                ),
                const SizedBox(height: 18.0),

                _buildFieldTitle('JOB TITLE'),
                TextFormField(
                  controller: _jobController,
                  decoration: _buildInputDecoration('Your occupation'),
                ),
                const SizedBox(height: 18.0),

                _buildFieldTitle('RELATIONSHIP GOAL'),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _relationshipGoal,
                      isExpanded: true,
                      style: AppTextStyles.bodyBold.copyWith(fontSize: 14.0),
                      items: const [
                        DropdownMenuItem(value: 'Serious relationship', child: Text('Serious relationship')),
                        DropdownMenuItem(value: "Let's see where it goes", child: Text("Let's see where it goes")),
                        DropdownMenuItem(value: 'Long-term partner', child: Text('Long-term partner')),
                        DropdownMenuItem(value: 'Something casual', child: Text('Something casual')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _relationshipGoal = val;
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 18.0),

                _buildFieldTitle('HEIGHT'),
                TextFormField(
                  controller: _heightController,
                  decoration: _buildInputDecoration('Height (e.g. 5\'6")'),
                ),
                const SizedBox(height: 32.0),

                // Save button
                SizedBox(
                  width: double.infinity,
                  height: 52.0,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26.0),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _saveProfile,
                    child: Text(
                      'SAVE CHANGES',
                      style: AppTextStyles.button.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 30.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0, left: 4.0),
      child: Text(
        title,
        style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.caption.copyWith(color: Colors.grey),
      filled: true,
      fillColor: AppColors.bgCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.0),
        borderSide: BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.0),
        borderSide: BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.0),
        borderSide: const BorderSide(color: AppColors.brandPrimary),
      ),
    );
  }
}

// ----------------------------------------------------
// 2. MY PROFILE SCREEN
// ----------------------------------------------------
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final navCubit = context.read<NavigationCubit>();
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: const SidebarScreenAppBar(title: 'My Profile'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            children: [
              // Avatar & Progress ring
              const SizedBox(height: 10.0),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 108.0,
                    height: 108.0,
                    child: CircularProgressIndicator(
                      value: 0.85, // 85% complete
                      strokeWidth: 4.0,
                      backgroundColor: AppColors.isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
                    ),
                  ),
                  Container(
                    width: 96.0,
                    height: 96.0,
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      shape: BoxShape.circle,
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10.0)],
                    ),
                    child: const Center(
                      child: Text('👨', style: TextStyle(fontSize: 54.0)),
                    ),
                  ),
                  Positioned(
                    bottom: 0.0,
                    right: 4.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
                      decoration: BoxDecoration(
                        color: AppColors.brandPrimary,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Text(
                        '85%',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                          fontSize: 9.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),

              // Name & verification badge
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Kawsar, 26',
                    style: AppTextStyles.h1.copyWith(fontSize: 20.0),
                  ),
                  const SizedBox(width: 6.0),
                  Container(
                    width: 18.0,
                    height: 18.0,
                    decoration: const BoxDecoration(
                      color: AppColors.brandPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.check, size: 10.0, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4.0),
              Text(
                'Product Designer · Pune',
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24.0),

              // Account statistics
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(20.0),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10.0)],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCol('124', 'Likes Received'),
                    _buildStatDivider(),
                    _buildStatCol('5', 'Boosts left'),
                    _buildStatDivider(),
                    _buildStatCol('150', 'Coins balance'),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),

              // Action Tiles
              _buildActionCard(
                icon: Icons.edit,
                color: AppColors.brandPrimary,
                title: 'Edit Profile details',
                subtitle: 'Update photos, bio, preferences',
                onTap: () => navCubit.navigateTo('edit_profile'),
              ),
              const SizedBox(height: 12.0),
              _buildActionCard(
                icon: Icons.bolt_rounded,
                color: AppColors.accentGold,
                title: 'Buy Boosts & Coins',
                subtitle: 'Get noticed 10x faster',
                onTap: () => navCubit.navigateTo('boosts_coins'),
              ),
              const SizedBox(height: 12.0),
              _buildActionCard(
                icon: Icons.workspace_premium_rounded,
                color: AppColors.accentBlue,
                title: 'Upgrade to Premium',
                subtitle: 'Unlock unlimited profile passes & replies',
                onTap: () => navCubit.navigateTo('premium'),
              ),
              const SizedBox(height: 24.0),

              // Horizontal photos preview list
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'MY PHOTOS',
                    style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary),
                  ),
                  GestureDetector(
                    onTap: () => navCubit.navigateTo('edit_profile'),
                    child: Text(
                      'Manage',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.brandPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              SizedBox(
                height: 120.0,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildPhotoThumb('https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=500&auto=format&fit=crop&q=80'),
                    _buildPhotoThumb('https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500&auto=format&fit=crop&q=80'),
                  ],
                ),
              ),
              const SizedBox(height: 30.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCol(String count, String label) {
    return Column(
      children: [
        Text(count, style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimary)),
        const SizedBox(height: 2.0),
        Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10.5)),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1.0,
      height: 36.0,
      color: AppColors.dividerOnWhite,
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22.0),
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyBold.copyWith(fontSize: 14.5)),
                  const SizedBox(height: 2.0),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20.0),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoThumb(String url) {
    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: CachedNetworkImage(
          imageUrl: url,
          width: 90.0,
          height: 120.0,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// 3. BOOSTS & COINS SCREEN
// ----------------------------------------------------
class BoostsCoinsScreen extends StatefulWidget {
  const BoostsCoinsScreen({super.key});

  @override
  State<BoostsCoinsScreen> createState() => _BoostsCoinsScreenState();
}

class _BoostsCoinsScreenState extends State<BoostsCoinsScreen> {
  int _selectedOptionIndex = 1; // 500 coins package selected by default
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _coinPackages = [
    {'coins': 100, 'price': 249, 'label': 'Basic pack'},
    {'coins': 500, 'price': 999, 'label': 'Best Value', 'popular': true},
    {'coins': 1200, 'price': 1999, 'label': 'Ultra Pack'},
  ];

  void _triggerPayment(Map<String, dynamic> pack) {
    setState(() => _isProcessing = true);
    
    // Simulate App Store / Play Store overlay
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            left: 24.0,
            right: 24.0,
            top: 20.0,
            bottom: MediaQuery.of(context).padding.bottom + 20.0,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF1E1E1E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // iOS/Android purchase sheet preview
              const Icon(Icons.fingerprint, color: AppColors.brandPrimary, size: 54.0),
              const SizedBox(height: 16.0),
              Text(
                'FTFL Date Checkout',
                style: AppTextStyles.h2.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 6.0),
              Text(
                'Confirm purchase of ${pack['coins']} Coins',
                style: AppTextStyles.caption.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 20.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Account', style: TextStyle(color: Colors.white60)),
                  Text('kawsar@design.com', style: AppTextStyles.bodyBold.copyWith(color: Colors.white)),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Divider(color: Colors.white24),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Price', style: TextStyle(color: Colors.white60)),
                  Text('₹${pack['price']}.00', style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 20.0)),
                ],
              ),
              const SizedBox(height: 28.0),
              SizedBox(
                width: double.infinity,
                height: 52.0,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26.0)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _completePurchase(pack);
                  },
                  child: Text('PAY & CONFIRM', style: AppTextStyles.button.copyWith(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 10.0),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => _isProcessing = false);
                },
                child: const Text('Cancel Payment', style: TextStyle(color: Colors.white30)),
              )
            ],
          ),
        );
      },
    );
  }

  void _completePurchase(Map<String, dynamic> pack) {
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          backgroundColor: Colors.white,
          title: const Center(child: Text('🎉 SUCCESS', style: TextStyle(color: AppColors.brandPrimary, fontWeight: FontWeight.bold))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10.0),
              Text(
                'Successfully credited ${pack['coins']} Coins to your account balance.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 20.0),
            ],
          ),
          actions: [
            Center(
              child: SizedBox(
                width: 140,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandPrimary),
                  onPressed: () {
                    Navigator.pop(context);
                    context.read<NavigationCubit>().goBack();
                  },
                  child: const Text('OKAY', style: TextStyle(color: Colors.white)),
                ),
              ),
            )
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: const SidebarScreenAppBar(title: 'Boosts & Coins'),
      body: SafeArea(
        child: _isProcessing
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary)),
                    SizedBox(height: 16.0),
                    Text('Processing purchase securely...', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.brandPrimary)),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Premium design visual top banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.brandGradientStart, AppColors.brandGradientEnd],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24.0),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12.0, offset: Offset(0, 4))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.bolt, color: Colors.white, size: 36.0),
                          const SizedBox(height: 12.0),
                          Text(
                            'Supercharge Your Matching',
                            style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 20.0),
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            'Use Coins to buy Boosts, Super-Likes, and send compliments directly to profiles you like.',
                            style: AppTextStyles.body.copyWith(color: Colors.white.withValues(alpha: 0.9), fontSize: 13.0, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28.0),

                    Text(
                      'COIN PACKAGES',
                      style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary),
                    ),
                    const SizedBox(height: 12.0),

                    // Package list
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _coinPackages.length,
                      itemBuilder: (context, index) {
                        final pack = _coinPackages[index];
                        final isSelected = _selectedOptionIndex == index;
                        final bool hasPopularTag = pack['popular'] ?? false;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedOptionIndex = index;
                              });
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(18.0),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgCard,
                                    borderRadius: BorderRadius.circular(16.0),
                                    border: Border.all(
                                      color: isSelected ? AppColors.brandPrimary : AppColors.divider,
                                      width: isSelected ? 2.0 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10.0),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentGold.withValues(alpha: 0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.monetization_on, color: AppColors.accentGold, size: 24.0),
                                      ),
                                      const SizedBox(width: 14.0),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${pack['coins']} Coins',
                                              style: AppTextStyles.bodyBold.copyWith(fontSize: 16.0),
                                            ),
                                            const SizedBox(height: 2.0),
                                            Text(
                                              pack['label'],
                                              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '₹${pack['price']}',
                                        style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimary, fontSize: 18.0),
                                      ),
                                    ],
                                  ),
                                ),
                                if (hasPopularTag)
                                  Positioned(
                                    top: -10.0,
                                    right: 20.0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                                      decoration: BoxDecoration(
                                        color: AppColors.brandPrimary,
                                        borderRadius: BorderRadius.circular(8.0),
                                      ),
                                      child: Text(
                                        'MOST POPULAR',
                                        style: AppTextStyles.caption.copyWith(
                                          color: Colors.white,
                                          fontSize: 9.0,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24.0),

                    // Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 54.0,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27.0)),
                          elevation: 0,
                        ),
                        onPressed: () => _triggerPayment(_coinPackages[_selectedOptionIndex]),
                        child: Text(
                          'BUY NOW',
                          style: AppTextStyles.button.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30.0),
                  ],
                ),
              ),
      ),
    );
  }
}

// ----------------------------------------------------
// 4. PREMIUM UPGRADE SCREEN
// ----------------------------------------------------
class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  int _selectedPlanIndex = 1; // 6 Months plan selected
  bool _isPurchasing = false;

  final List<Map<String, dynamic>> _plans = [
    {'months': 1, 'price': 349, 'origPrice': 349, 'label': 'Monthly'},
    {'months': 6, 'price': 199, 'origPrice': 349, 'label': 'Popular', 'save': 'Save 43%'},
    {'months': 12, 'price': 129, 'origPrice': 349, 'label': 'Best Value', 'save': 'Save 63%'},
  ];

  void _buyPremium() {
    setState(() => _isPurchasing = true);
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (!mounted) return;
      setState(() => _isPurchasing = false);
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          backgroundColor: AppColors.bgCard,
          title: const Center(
            child: Icon(Icons.verified_user_rounded, color: AppColors.brandPrimary, size: 56.0),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'YOU ARE GOLD!',
                style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimary, letterSpacing: 1.0),
              ),
              const SizedBox(height: 10.0),
              const Text(
                'Premium subscription active. All features unlocked.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            Center(
              child: SizedBox(
                width: 140.0,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandPrimary),
                  onPressed: () {
                    Navigator.pop(context);
                    context.read<NavigationCubit>().goBack();
                  },
                  child: const Text('LET\'S GO', style: TextStyle(color: Colors.white)),
                ),
              ),
            )
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: const SidebarScreenAppBar(title: 'Premium Plan'),
      body: SafeArea(
        child: _isPurchasing
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary)),
                    SizedBox(height: 16.0),
                    Text('Upgrading account to Premium...', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.brandPrimary)),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Glassmorphic Premium card representation
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        border: Border.all(color: AppColors.accentGold, width: 2.0),
                        borderRadius: BorderRadius.circular(24.0),
                        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 16.0, offset: Offset(0, 6))],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: AppColors.isDarkMode ? Colors.amber.shade900.withValues(alpha: 0.2) : const Color(0xFFFCF4E6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.star, color: AppColors.accentGold, size: 40.0),
                          ),
                          const SizedBox(height: 16.0),
                          Text('FTFL GOLD ACCESS', style: AppTextStyles.display.copyWith(color: AppColors.brandPrimary, fontSize: 22.0)),
                          const SizedBox(height: 6.0),
                          Text(
                            'Step up your dating experience',
                            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 13.0),
                          ),
                          const SizedBox(height: 20.0),
                          Divider(color: AppColors.divider),
                          const SizedBox(height: 10.0),
                          _buildBenefitRow(Icons.all_inclusive, 'Unlimited Likes passed'),
                          _buildBenefitRow(Icons.visibility, 'See who matches & likes you'),
                          _buildBenefitRow(Icons.chat_bubble_outline, 'Unlimited direct replies'),
                          _buildBenefitRow(Icons.tune, 'Filter matches by education & diet'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28.0),

                    Text(
                      'CHOOSE A PLAN',
                      style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary),
                    ),
                    const SizedBox(height: 12.0),

                    // Sub plans grid
                    Row(
                      children: List.generate(_plans.length, (idx) {
                        final plan = _plans[idx];
                        final isSelected = _selectedPlanIndex == idx;
                        final bool hasLabel = plan['save'] != null;

                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: idx == 1 ? 6.0 : 0.0),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedPlanIndex = idx;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 8.0),
                                decoration: BoxDecoration(
                                  color: AppColors.bgCard,
                                  border: Border.all(
                                    color: isSelected ? AppColors.brandPrimary : AppColors.divider,
                                    width: isSelected ? 2.0 : 1.0,
                                  ),
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                child: Column(
                                  children: [
                                    if (hasLabel)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
                                        decoration: BoxDecoration(
                                          color: AppColors.brandPrimary,
                                          borderRadius: BorderRadius.circular(6.0),
                                        ),
                                        child: Text(
                                          plan['save'],
                                          style: const TextStyle(fontSize: 8.0, color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                      )
                                    else
                                      const SizedBox(height: 14.0),
                                    const SizedBox(height: 10.0),
                                    Text('${plan['months']} Mon', style: AppTextStyles.bodyBold.copyWith(fontSize: 16.0)),
                                    const SizedBox(height: 8.0),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text('₹${plan['price']}', style: AppTextStyles.h1.copyWith(color: AppColors.brandPrimary, fontSize: 18.0)),
                                        Text('/mo', style: AppTextStyles.caption.copyWith(fontSize: 10.0)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 32.0),

                    // CTA Upgrade Button
                    SizedBox(
                      width: double.infinity,
                      height: 54.0,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27.0)),
                          elevation: 0,
                        ),
                        onPressed: _buyPremium,
                        child: Text(
                          'UPGRADE NOW',
                          style: AppTextStyles.button.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30.0),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildBenefitRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.brandPrimary, size: 18.0),
          const SizedBox(width: 12.0),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body.copyWith(fontSize: 13.0, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 5. PREFERENCES SCREEN
// ----------------------------------------------------
class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  String _showGender = 'Women';
  double _distanceKm = 10.0;
  RangeValues _ageRange = const RangeValues(21, 30);
  bool _premiumFilters = false;

  void _savePreferences() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Preferences saved successfully.'),
        backgroundColor: AppColors.accentGreen,
      ),
    );
    context.read<NavigationCubit>().goBack();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: const SidebarScreenAppBar(title: 'Preferences'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MATCHING PREFERENCES', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
              const SizedBox(height: 12.0),

              // Show Me Gender choice
              _buildSettingCard(
                title: 'Show me profiles',
                child: Row(
                  children: ['Women', 'Men', 'Everyone'].map((g) {
                    final isSel = _showGender == g;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ChoiceChip(
                          showCheckmark: false,
                          label: Text(g),
                          selected: isSel,
                          selectedColor: AppColors.brandPrimary,
                          labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold),
                          onSelected: (val) {
                            if (val) {
                              setState(() => _showGender = g);
                            }
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14.0),

              // Distance limit slider
              _buildSettingCard(
                title: 'Max Distance: ${_distanceKm.round()} km',
                child: Slider(
                  value: _distanceKm,
                  min: 2,
                  max: 80,
                  activeColor: AppColors.brandPrimary,
                  inactiveColor: Colors.grey.shade200,
                  onChanged: (val) {
                    setState(() {
                      _distanceKm = val;
                    });
                  },
                ),
              ),
              const SizedBox(height: 14.0),

              // Age limit range slider
              _buildSettingCard(
                title: 'Age Range: ${_ageRange.start.round()} - ${_ageRange.end.round()}',
                child: RangeSlider(
                  values: _ageRange,
                  min: 18,
                  max: 60,
                  activeColor: AppColors.brandPrimary,
                  inactiveColor: Colors.grey.shade200,
                  onChanged: (val) {
                    setState(() {
                      _ageRange = val;
                    });
                  },
                ),
              ),
              const SizedBox(height: 24.0),

              // Advanced Filters (Premium promo toggle)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('ADVANCED FILTERS', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
                    decoration: BoxDecoration(color: AppColors.accentGold, borderRadius: BorderRadius.circular(6.0)),
                    child: const Text('PREMIUM', style: TextStyle(fontSize: 8.5, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),

              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Filter by Love Language', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
                      subtitle: const Text('Only match with same love styles', style: TextStyle(fontSize: 11.5)),
                      value: _premiumFilters,
                      activeColor: AppColors.brandPrimary,
                      onChanged: (val) {
                        setState(() {
                          _premiumFilters = val;
                        });
                      },
                    ),
                    Divider(color: AppColors.dividerOnWhite),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Filter by Education Level', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
                      trailing: const Icon(Icons.lock, color: Colors.grey, size: 18.0),
                      onTap: () => context.read<NavigationCubit>().navigateTo('premium'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32.0),

              // Save preferences
              SizedBox(
                width: double.infinity,
                height: 52.0,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26.0)),
                  ),
                  onPressed: _savePreferences,
                  child: Text(
                    'SAVE PREFERENCES',
                    style: AppTextStyles.button.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodyBold.copyWith(fontSize: 14.5)),
          const SizedBox(height: 12.0),
          child,
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 6. PRIVACY & SAFETY SCREEN
// ----------------------------------------------------
class PrivacySafetyScreen extends StatefulWidget {
  const PrivacySafetyScreen({super.key});

  @override
  State<PrivacySafetyScreen> createState() => _PrivacySafetyScreenState();
}

class _PrivacySafetyScreenState extends State<PrivacySafetyScreen> {
  bool _isIncognito = false;
  bool _readReceipts = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: const SidebarScreenAppBar(title: 'Privacy & Safety'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            Text('PRIVACY SETTINGS', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
            const SizedBox(height: 12.0),

            // Settings toggles card
            Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Go Incognito', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
                    subtitle: const Text('Your profile is hidden except to those you already liked.', style: TextStyle(fontSize: 11.5)),
                    value: _isIncognito,
                    activeColor: AppColors.brandPrimary,
                    onChanged: (val) {
                      setState(() {
                        _isIncognito = val;
                      });
                    },
                  ),
                  Divider(color: AppColors.dividerOnWhite),
                  SwitchListTile(
                    title: const Text('Read Receipts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
                    subtitle: const Text('Show other users when you have read their chat messages.', style: TextStyle(fontSize: 11.5)),
                    value: _readReceipts,
                    activeColor: AppColors.brandPrimary,
                    onChanged: (val) {
                      setState(() {
                        _readReceipts = val;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28.0),

            Text('SAFETY RESOURCES', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
            const SizedBox(height: 12.0),

            _buildSafetyGuide('Dating Safely Guidelines', 'Read tips on how to prepare for dynamic matches safely.'),
            const SizedBox(height: 10.0),
            _buildSafetyGuide('Reporting and Blocking profiles', 'How to easily report spam or offensive behavior.'),
            const SizedBox(height: 10.0),
            _buildSafetyGuide('Online Security & Scams', 'Recognize warning signs of fishing profiles online.'),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyGuide(String title, String desc) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield, color: AppColors.brandPrimary),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyBold.copyWith(fontSize: 13.5)),
                const SizedBox(height: 2.0),
                Text(desc, style: AppTextStyles.caption.copyWith(fontSize: 11.0)),
              ],
            ),
          ),
          const Icon(Icons.open_in_new, color: Colors.grey, size: 16.0),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 7. HELP & SUPPORT SCREEN
// ----------------------------------------------------
class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _supportFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  String _faqOpenIndex = '';

  void _submitSupportTicket() {
    if (_supportFormKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          title: const Text('✉️ Ticket Submitted', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('We have received your support request. Our support team will reach out via email shortly.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _emailController.clear();
                _messageController.clear();
              },
              child: const Text('CLOSE'),
            )
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: const SidebarScreenAppBar(title: 'Help & Support'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FREQUENTLY ASKED QUESTIONS', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
              const SizedBox(height: 12.0),

              // FAQ accordions
              _buildFaqItem('1', 'How does matching work?', 'Matches occur when both users pass (swipe right) on each other\'s profile card. Once a match is made, you can chat.'),
              _buildFaqItem('2', 'How to get profile verified?', 'Go to My Profile and tap "Verify Profile". You will be asked to upload a quick selfie following the instructions.'),
              _buildFaqItem('3', 'How can I undo a profile pass?', 'You can tap the Undo button at the top-left of the profile cards to revert your last swipe. Unlocking Undo requires Premium.'),
              const SizedBox(height: 28.0),

              Text('CONTACT SUPPORT', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
              const SizedBox(height: 12.0),

              // Form ticket
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Form(
                  key: _supportFormKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        decoration: _buildInputDecoration('Your email address'),
                        validator: (val) => val == null || !val.contains('@') ? 'Enter a valid email' : null,
                      ),
                      const SizedBox(height: 12.0),
                      TextFormField(
                        controller: _messageController,
                        maxLines: 4,
                        decoration: _buildInputDecoration('Describe your issue or query...'),
                        validator: (val) => val == null || val.isEmpty ? 'Message cannot be empty' : null,
                      ),
                      const SizedBox(height: 16.0),
                      SizedBox(
                        width: double.infinity,
                        height: 48.0,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
                          ),
                          onPressed: _submitSupportTicket,
                          child: const Text('SUBMIT TICKET', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqItem(String id, String ques, String ans) {
    final bool isOpen = _faqOpenIndex == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _faqOpenIndex = isOpen ? '' : id;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(ques, style: AppTextStyles.bodyBold.copyWith(fontSize: 13.5))),
                  Icon(isOpen ? Icons.expand_less : Icons.expand_more, size: 20.0, color: Colors.grey),
                ],
              ),
              if (isOpen) ...[
                const SizedBox(height: 10.0),
                Divider(color: AppColors.dividerOnWhite),
                const SizedBox(height: 6.0),
                Text(
                  ans,
                  style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 12.5, height: 1.4),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.caption.copyWith(color: Colors.grey),
      filled: true,
      fillColor: AppColors.isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: const BorderSide(color: AppColors.brandPrimary),
      ),
    );
  }
}

// ----------------------------------------------------
// 8. SETTINGS SCREEN
// ----------------------------------------------------
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNewsletter = false;

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        title: const Text('⚠️ Delete Account?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('This action is permanent. All your matches, chats, and subscriptions will be deleted forever.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account deleted.'), backgroundColor: Colors.red),
              );
              context.read<NavigationCubit>().navigateTo('splash');
            },
            child: const Text('DELETE', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: const SidebarScreenAppBar(title: 'Settings'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            Text('ACCOUNT INFO', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
            const SizedBox(height: 12.0),

            _buildSettingsListTile('Phone Number', '+91 98765 43210'),
            const SizedBox(height: 8.0),
            _buildSettingsListTile('Email', 'kawsar@design.com'),
            const SizedBox(height: 28.0),

            Text('NOTIFICATIONS', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
            const SizedBox(height: 12.0),

            Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Push Notifications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
                    subtitle: const Text('Direct match, chat message alerts', style: TextStyle(fontSize: 11.5)),
                    value: _pushNotifications,
                    activeColor: AppColors.brandPrimary,
                    onChanged: (val) {
                      setState(() {
                        _pushNotifications = val;
                      });
                    },
                  ),
                  Divider(color: AppColors.dividerOnWhite),
                  SwitchListTile(
                    title: const Text('Email Updates', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
                    subtitle: const Text('Weekly match reviews & product alerts', style: TextStyle(fontSize: 11.5)),
                    value: _emailNewsletter,
                    activeColor: AppColors.brandPrimary,
                    onChanged: (val) {
                      setState(() {
                        _emailNewsletter = val;
                      });
                    },
                  ),
                ],
              ),
            ),
             const SizedBox(height: 28.0),

            Text('APP THEME', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
            const SizedBox(height: 12.0),

            Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: AppColors.divider),
              ),
              child: BlocBuilder<ThemeCubit, bool>(
                builder: (context, isDark) {
                  return SwitchListTile(
                    title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
                    subtitle: const Text('Enable rich dark theme styling', style: TextStyle(fontSize: 11.5)),
                    value: isDark,
                    activeColor: AppColors.brandPrimary,
                    onChanged: (val) {
                      context.read<ThemeCubit>().toggleTheme(val);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 28.0),

            Text('DANGER ZONE', style: AppTextStyles.eyebrow.copyWith(color: AppColors.brandPrimary)),
            const SizedBox(height: 12.0),

            GestureDetector(
              onTap: _confirmDeleteAccount,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: AppColors.accentRed.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.delete_forever, color: Colors.red),
                    const SizedBox(width: 12.0),
                    Text(
                      'Delete Account Permanently',
                      style: AppTextStyles.bodyBold.copyWith(color: Colors.red, fontSize: 14.0),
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

  Widget _buildSettingsListTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyBold.copyWith(fontSize: 14.0)),
          Text(value, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 13.0)),
        ],
      ),
    );
  }
}

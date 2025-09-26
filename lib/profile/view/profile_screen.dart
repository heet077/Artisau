import 'package:aartisau/core/constants/color.dart';
import 'package:aartisau/profile/provider/user_provider.dart';
import 'package:aartisau/profile/view/add_address_dialog.dart';
import 'package:aartisau/profile/view/address_card.dart';
import 'package:aartisau/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../profile/models/user_model.dart';
import '../../profile/models/address_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUserProfile();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.watch<UserProvider>().user;
    if (user != null) {
      _nameController.text = user.name ?? '';
      _emailController.text = user.email ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => SplashScreen()),
      (route) => false,
    );
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.user;
    if (currentUser == null) return;

    final updatedUser = UserModel(
      id: currentUser.id,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      addresses: currentUser.addresses,
    );

    await userProvider.updateUserProfile(updatedUser);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(userProvider.error ?? 'Profile updated successfully'),
        backgroundColor: userProvider.error != null ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        if (userProvider.isLoading) {
          return const Scaffold(
            body: Center(
                child: CircularProgressIndicator(
                    color: AartisauColors.buttonColor)),
          );
        }

        return Scaffold(
          backgroundColor: AartisauColors.background,
          appBar: AppBar(
            backgroundColor: AartisauColors.buttonColor,
            title: const Text(
              'Profile',
              style: TextStyle(color: AartisauColors.brandWhite),
            ),
            centerTitle: true,
            elevation: 0,
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AartisauColors.greyText,
              labelColor: AartisauColors.brandWhite,
              unselectedLabelColor: AartisauColors.greyText,
              tabs: const [Tab(text: 'Personal Info'), Tab(text: 'Addresses')],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: AartisauColors.brandWhite),
                onPressed: _logout,
              ),
            ],
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildPersonalInfoTab(userProvider),
              _buildAddressesTab(userProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPersonalInfoTab(UserProvider userProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildTextField(_nameController, 'Name', Icons.person),
            const SizedBox(height: 20),
            _buildTextField(_emailController, 'Email', Icons.email,
                isEmail: true),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: userProvider.isLoading ? null : _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AartisauColors.buttonColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: userProvider.isLoading
                    ? const CircularProgressIndicator(
                        color: AartisauColors.brandWhite, strokeWidth: 2)
                    : const Text('Update Profile',
                        style: TextStyle(
                            fontSize: 16, color: AartisauColors.brandWhite)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressesTab(UserProvider userProvider) {
    final addresses = userProvider.user?.addresses ?? [];

    // Use CustomScrollView so the whole tab (including the button) scrolls smoothly
    if (addresses.isEmpty) {
      return CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(20),
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => _showAddAddressDialog(),
                icon: const Icon(Icons.add, color: AartisauColors.brandWhite),
                label: const Text('Add New Address',
                    style: TextStyle(
                        color: AartisauColors.brandWhite, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AartisauColors.buttonColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off,
                      size: 64, color: AartisauColors.borderGrey),
                  const SizedBox(height: 16),
                  Text('No addresses added yet',
                      style: TextStyle(
                          fontSize: 18,
                          color: AartisauColors.greyText,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Text('Add your first address to get started',
                      style: TextStyle(
                          fontSize: 14, color: AartisauColors.blackText)),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.all(20),
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _showAddAddressDialog(),
              icon: const Icon(Icons.add, color: AartisauColors.brandWhite),
              label: const Text('Add New Address',
                  style: TextStyle(
                      color: AartisauColors.brandWhite, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AartisauColors.buttonColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AddressCard(
                address: addresses[index],
                onEdit: () => _showEditAddressDialog(addresses[index]),
                onDelete: () => _confirmAndDelete(addresses[index]),
              ),
            ),
            childCount: addresses.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
      ],
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {bool isEmail = false}) {
    return Container(
      decoration: BoxDecoration(
        color: AartisauColors.brandWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AartisauColors.greyText.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: AartisauColors.greyText),
          prefixIcon: Icon(icon, color: AartisauColors.greyText),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AartisauColors.buttonColor, width: 2),
          ),
        ),
        validator: (value) {
          if (value?.trim().isEmpty ?? true) return 'Please enter your $label';
          if (isEmail && !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value!)) {
            return 'Please enter a valid email address';
          }
          return null;
        },
      ),
    );
  }

  void _showAddAddressDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddAddressDialog(),
    );
  }

  void _showEditAddressDialog(AddressModel address) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddAddressDialog(existingAddress: address),
    );
  }

  void _confirmAndDelete(AddressModel address) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Delete Address'),
        content: Text('Are you sure you want to delete "${address.label}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final userProvider = context.read<UserProvider>();
              await userProvider.deleteUserAddress(address.id!);
              if (!mounted) return;
              final message = userProvider.error ?? 'Address deleted';
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor:
                      userProvider.error == null ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

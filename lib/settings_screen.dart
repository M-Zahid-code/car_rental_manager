import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'state_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  bool _isEditingName = false;
  bool _isPickingImage = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = context.read<CarRentalState>().ownerName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAndSaveImage(ImageSource source) async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) {
        setState(() => _isPickingImage = false);
        return;
      }

      // Copy into the app's permanent documents directory so the photo
      // survives even if the original gallery/camera file is removed.
      final appDir = await getApplicationDocumentsDirectory();
      final ext = p.extension(picked.path).isNotEmpty
          ? p.extension(picked.path)
          : '.jpg';
      final fileName =
          'profile_photo_${DateTime.now().millisecondsSinceEpoch}$ext';
      final savedPath = p.join(appDir.path, fileName);
      final savedFile = await File(picked.path).copy(savedPath);

      if (!mounted) return;
      context.read<CarRentalState>().updateProfileImage(savedFile.path);
      setState(() => _isPickingImage = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPickingImage = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not set profile photo: $e')),
      );
    }
  }

  void _showImageSourceSheet(BuildContext context, bool hasExistingPhoto) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 16, bottom: 8),
                child: Text('Update Profile Photo',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera, color: Colors.blue),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickAndSaveImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.blue),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickAndSaveImage(ImageSource.gallery);
                },
              ),
              if (hasExistingPhoto)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('Remove Photo',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.read<CarRentalState>().removeProfileImage();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CarRentalState>();

    // Sycn name if change happens elsewhere
    if (!_isEditingName && _nameController.text != state.ownerName) {
      _nameController.text = state.ownerName;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Settings',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Owner Profile Card
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Stack(
                    children: [
                      GestureDetector(
                        onTap: () => _showImageSourceSheet(
                            context, state.profileImagePath != null),
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Colors.blue, Colors.indigo],
                            ),
                          ),
                          child: ClipOval(
                            child: state.profileImagePath != null
                                ? Image.file(
                                    File(state.profileImagePath!),
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(Icons.person,
                                                color: Colors.white, size: 48),
                                  )
                                : (_isPickingImage
                                    ? const Padding(
                                        padding: EdgeInsets.all(24.0),
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2),
                                      )
                                    : const Icon(Icons.person,
                                        color: Colors.white, size: 48)),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => _showImageSourceSheet(
                              context, state.profileImagePath != null),
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color:
                                      Theme.of(context).scaffoldBackgroundColor,
                                  width: 2),
                            ),
                            child: const Icon(Icons.camera_alt,
                                color: Colors.white, size: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_isEditingName) ...[
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Fleet Owner Name',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () {
                            state.updateOwnerName(_nameController.text);
                            setState(() {
                              _isEditingName = false;
                            });
                          },
                        ),
                      ),
                    ),
                  ] else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          state.ownerName,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.edit,
                              size: 16, color: Colors.blue),
                          onPressed: () {
                            setState(() {
                              _isEditingName = true;
                            });
                          },
                        ),
                      ],
                    ),
                    const Text(
                      'Authorized Fleet Administrator',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ]
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Preferences heading
          const Text(
            'Preferences',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Dark Theme Toggle Card
          Card(
            child: SwitchListTile(
              secondary:
                  const Icon(Icons.dark_mode, color: Colors.orangeAccent),
              title: const Text('Dark Mode'),
              subtitle: Text(state.isDarkMode == true
                  ? 'Always On'
                  : 'Adaptive/Follow System'),
              value: state.isDarkMode == true,
              onChanged: (val) {
                state.updateDarkMode(val ? true : null);
              },
            ),
          ),
          const SizedBox(height: 12),

          // Currency Dropdown Selector Card
          Card(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.attach_money,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Currency Fleet Unit',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('Current: ${state.currencyUnit}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  DropdownButton<String>(
                    value: state.currencyUnit,
                    items: ["USD", "PKR", "EUR", "GBP"].map((code) {
                      return DropdownMenuItem<String>(
                        value: code,
                        child: Text(code),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        state.updateCurrencyUnit(newValue);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // System maintenance heading
          const Text(
            'System Maintenance',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Logout Card
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.orange),
              title: const Text('Log Out'),
              subtitle: const Text(
                  'You can log back in anytime with the same account'),
              onTap: () => _confirmLogoutDialog(context, state),
            ),
          ),
          const SizedBox(height: 12),

          // Database Reset Block
          Card(
            color: Colors.red.withOpacity(0.08),
            elevation: 0,
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Colors.redAccent, width: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reset Database to Demo Defaults',
                    style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'This will wipe current bookings / fleet settings and reload premium demo cars (Tesla, Mustang, RAV4) and original schedules. This cannot be undone.',
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _confirmResetDialog(context, state),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Wipe & Load Sample Demo',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
          const Center(
            child: Text(
              'Car Rental Manager Premium • v1.5.0\nDesigned beautifully by Muhammad Zahid',
              style: TextStyle(color: Colors.grey, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _confirmLogoutDialog(BuildContext context, CarRentalState state) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Log Out?'),
          content: const Text(
              'You will need to log in again with your username and password to access the app.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                state.logout();
              },
              child:
                  const Text('Log Out', style: TextStyle(color: Colors.orange)),
            ),
          ],
        );
      },
    );
  }

  void _confirmResetDialog(BuildContext context, CarRentalState state) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset Database?'),
          content: const Text(
              'Are you absolutely sure you want to revert all records to original sample demo data?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                state.resetToDefaults();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Re-seeded premium demo data successfully.')),
                );
              },
              child: const Text('Clear Everything',
                  style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}

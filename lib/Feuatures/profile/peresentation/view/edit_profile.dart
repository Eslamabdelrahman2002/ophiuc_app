import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../Core/my_text_field.dart';
import '../../../../Core/utils/assets_images.dart';
import '../../../../Core/utils/label.dart';
import '../../../../Core/utils/my_button.dart';

import 'package:graduation_project/Feuatures/uathentication/data/model/patient_model.dart';

import '../meneger/profile_cubit.dart';
import '../meneger/profile_state.dart';

class EditProfileScreen extends StatefulWidget {
  final PatientModel initialProfile;

  const EditProfileScreen({
    super.key,
    required this.initialProfile,
  });

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  File? _selectedImage; // Stores the locally selected image file for preview
  late final TextEditingController firstNameController;
  late final TextEditingController lastNameController;
  late final TextEditingController emailController;
  late final TextEditingController ageController;
  late final TextEditingController heightController;
  late final TextEditingController weightController;
  late final TextEditingController bloodTypeController; // This is not used in PatientModel
  String? _selectedGender;

  bool _isDialogShowing = false; // Add this flag to manage dialog state

  @override
  void initState() {
    super.initState();
    firstNameController = TextEditingController(text: widget.initialProfile.firstName);
    lastNameController = TextEditingController(text: widget.initialProfile.lastName);
    emailController = TextEditingController(text: widget.initialProfile.email);
    ageController = TextEditingController(text: widget.initialProfile.age?.toString());
    heightController = TextEditingController(text: widget.initialProfile.height.toString());
    weightController = TextEditingController(text: widget.initialProfile.weight.toString());
    bloodTypeController = TextEditingController(text: ''); // Still here but not mapped to model

    // Initialize _selectedGender with the string representation ('Male'/'Female')
    _selectedGender = widget.initialProfile.gender;
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    bloodTypeController.dispose();
    super.dispose();
  }

  // --- MODIFIED mapGenderToApiValue FUNCTION ---
  String? mapGenderToApiValue(String gender) {
    if (gender == 'Male') {
      return '0';
    } else if (gender == 'Female') {
      return '1';
    }
    return null; // Return null if gender is neither 'Male' nor 'Female'
  }
  // --- END MODIFIED FUNCTION ---

  /// Collects current text field values and the selected image (if any)
  /// and calls the cubit to update the profile data.
  void _saveProfileChanges() {
    final updatedData = {
      'firstName': firstNameController.text.trim(),
      'lastName': lastNameController.text.trim(),
      'email': emailController.text.trim(),
      // Ensure these are parsed correctly to numbers if backend expects them as such
      'age': int.tryParse(ageController.text.trim()),
      'height': double.tryParse(heightController.text.trim()),
      'weight': double.tryParse(weightController.text.trim()),
      'gender': _selectedGender != null ? mapGenderToApiValue(_selectedGender!) : null,
      // Note: Do NOT add 'img' to updatedData here. The cubit handles it internally
      // if imageFile is passed as a separate parameter.
    };

    // Call the cubit's updateUserProfile method, passing both
    // the text data and the selected image file.
    context.read<ProfileCubit>().updateUserProfile(
      updatedData,
      imageFile: _selectedImage, // Pass the selected image file here
    );
  }

  // Centralized dialog management
  void _showLoadingDialog() {
    if (!_isDialogShowing) {
      _isDialogShowing = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.white)),
      ).then((_) {
        // Ensure the flag is reset even if dialog is popped by system (e.g., back button)
        _isDialogShowing = false;
      });
    }
  }

  void _hideLoadingDialog() {
    if (_isDialogShowing && Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
      _isDialogShowing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        // Manage loading state: show/hide a progress dialog
        if (state is ProfileUpdating) {
          _showLoadingDialog();
        } else {
          _hideLoadingDialog();
        }

        // Handle success state: show a success message and pop the screen
        if (state is ProfileUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          // Pop back to ProfileBody after successful update,
          // passing `true` to indicate a successful update that might need a refresh.
          Navigator.pop(context, true);
        }
        // Handle failure state: show an error message
        else if (state is ProfileFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(Assets.background),
              fit: BoxFit.cover,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_outlined, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context); // Go back to previous screen
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: const Color(0xFF30A77A).withOpacity(.3),
                        backgroundImage: _selectedImage != null
                            ? FileImage(_selectedImage!) as ImageProvider<Object>
                            : (widget.initialProfile.img != null && widget.initialProfile.img!.startsWith('http'))
                            ? NetworkImage(widget.initialProfile.img!) as ImageProvider<Object>
                            : null,
                        child: (_selectedImage == null && (widget.initialProfile.img == null || !widget.initialProfile.img!.startsWith('http')))
                            ? const FaIcon(
                          FontAwesomeIcons.images,
                          color: Colors.white,
                          size: 60,
                        )
                            : null,
                      ),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.edit, color: Colors.grey.withOpacity(.9)),
                          onPressed: _pickImage, // Call image picker
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  // Use null-aware operators for safety
                  "${widget.initialProfile.firstName ?? ''} ${widget.initialProfile.lastName ?? ''}",
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  "${widget.initialProfile.age ?? ''} years old",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF494949).withOpacity(.9),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 26),
                Label(text: 'First Name'),
                const SizedBox(height: 8),
                MyTextField(
                  text: 'Enter your first name',
                  controller: firstNameController,
                  prefixIcon: Icons.person,
                  keyboardType: TextInputType.name,
                ),
                const SizedBox(height: 26),
                Label(text: 'Last Name'),
                const SizedBox(height: 8),
                MyTextField(
                  text: 'Enter your last name',
                  controller: lastNameController,
                  prefixIcon: Icons.person,
                  keyboardType: TextInputType.name,
                ),
                const SizedBox(height: 26),
                Label(text: 'Email'),
                const SizedBox(height: 8),
                MyTextField(
                  text: 'Enter your email',
                  controller: emailController,
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 26),
                Label(text: 'Age'),
                const SizedBox(height: 8),
                MyTextField(
                  text: 'Enter your age',
                  controller: ageController,
                  prefixIcon: Icons.calendar_today,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 26),
                Label(text: 'Gender'),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Radio<String>(
                      value: 'Male',
                      groupValue: _selectedGender,
                      onChanged: (String? value) {
                        setState(() {
                          _selectedGender = value;
                        });
                      },
                      activeColor: const Color(0xFF30A77A).withOpacity(.3),
                    ),
                    const Label(text: "Male"),
                    Radio<String>(
                      value: 'Female',
                      groupValue: _selectedGender,
                      onChanged: (String? value) {
                        setState(() {
                          _selectedGender = value;
                        });
                      },
                      activeColor: const Color(0xFF30A77A).withOpacity(.3),
                    ),
                    const Label(text: "Female"),
                  ],
                ),
                const SizedBox(height: 30),
                MyButton(
                  text: 'Save Changes',
                  function: _saveProfileChanges, // This will trigger the update
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Handles picking an image from the gallery.
  /// The actual update (including image) will be triggered by _saveProfileChanges.
  Future<void> _pickImage() async {
    try {
      final status = await Permission.photos.request();
      if (status.isGranted) {
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(source: ImageSource.gallery);

        if (pickedFile != null) {
          setState(() {
            _selectedImage = File(pickedFile.path); // Update local state for immediate preview
            // Do NOT call cubit.updateUserProfile here.
            // The actual update will happen when the "Save Changes" button is pressed.
          });
          // The cubit's updateUserProfile will be called by _saveProfileChanges
          // which now takes the _selectedImage as a parameter.
        }
      } else {
        // Consider opening app settings to enable permission
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permission denied to access gallery. Please enable it in settings.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }
}
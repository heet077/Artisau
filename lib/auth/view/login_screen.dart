// import 'package:aartisau/auth/view/otp_screen.dart';
// import 'package:aartisau/core/constants/colors.dart';
// import 'package:aartisau/auth/provider/auth_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';

// class LoginScreen extends StatefulWidget {
//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final TextEditingController _phoneController = TextEditingController();
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     _phoneController.dispose();
//     super.dispose();
//   }

//   String? _validatePhone(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your phone number';
//     }
//     if (value.length != 10) {
//       return 'Phone number must be 10 digits';
//     }
//     if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
//       return 'Please enter a valid phone number';
//     }
//     return null;
//   }

//   void _sendOTP() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() => _isLoading = true);
//       final authProvider = Provider.of<AuthProvider>(context, listen: false);
//       final phone = _phoneController.text.trim();

//       bool success = await authProvider.sendOtp('+91', phone);

//       setState(() => _isLoading = false);

//       if (success) {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => OTPVerificationScreen(phoneNumber: phone),
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed to send OTP. Try again.")),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.white,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 24.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 SizedBox(height: 60),
//                 Container(
//                   padding: EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: AppColors.orangeLight,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Image.asset(
//                     'assets/icons/logo.png',
//                     height: 80,
//                     width: 80,
//                   ),
//                 ),
//                 SizedBox(height: 20),
//                 Text(
//                   'Aartisau',
//                   style: TextStyle(
//                     fontSize: 32,
//                     fontWeight: FontWeight.bold,
//                     color: AppColors.grey800,
//                   ),
//                 ),
//                 SizedBox(height: 8),
//                 Text(
//                   'Handmade Products, Just for You',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: AppColors.grey600,
//                   ),
//                 ),
//                 SizedBox(height: 80),
//                 Text(
//                   'Welcome Back!',
//                   style: TextStyle(
//                     fontSize: 28,
//                     fontWeight: FontWeight.bold,
//                     color: AppColors.grey800,
//                   ),
//                 ),
//                 SizedBox(height: 8),
//                 Text(
//                   'Enter your phone number to continue',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: AppColors.grey600,
//                   ),
//                 ),
//                 SizedBox(height: 40),
//                 Form(
//                   key: _formKey,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Phone Number',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.grey800,
//                         ),
//                       ),
//                       SizedBox(height: 12),
//                       Container(
//                         decoration: BoxDecoration(
//                           color: AppColors.grey50,
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(color: AppColors.grey300),
//                         ),
//                         child: Row(
//                           children: [
//                             Container(
//                               padding: EdgeInsets.symmetric(
//                                   horizontal: 16, vertical: 18),
//                               decoration: BoxDecoration(
//                                 color: AppColors.grey100,
//                                 borderRadius: BorderRadius.only(
//                                   topLeft: Radius.circular(12),
//                                   bottomLeft: Radius.circular(12),
//                                 ),
//                               ),
//                               child: Row(
//                                 children: [
//                                   Text('🇮🇳', style: TextStyle(fontSize: 20)),
//                                   SizedBox(width: 8),
//                                   Text(
//                                     '+91',
//                                     style: TextStyle(
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.w600,
//                                       color: AppColors.grey800,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             Expanded(
//                               child: TextFormField(
//                                 controller: _phoneController,
//                                 keyboardType: TextInputType.phone,
//                                 maxLength: 10,
//                                 decoration: InputDecoration(
//                                   hintText: 'Enter phone number',
//                                   hintStyle:
//                                       TextStyle(color: AppColors.grey500),
//                                   border: InputBorder.none,
//                                   contentPadding: EdgeInsets.symmetric(
//                                       horizontal: 16, vertical: 18),
//                                   counterText: '',
//                                 ),
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.grey800,
//                                 ),
//                                 inputFormatters: [
//                                   FilteringTextInputFormatter.digitsOnly,
//                                   LengthLimitingTextInputFormatter(10),
//                                 ],
//                                 validator: _validatePhone,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 SizedBox(height: 40),
//                 Container(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: _isLoading ? null : _sendOTP,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AartisauColors.background,
//                       foregroundColor: AppColors.white,
//                       padding: EdgeInsets.symmetric(vertical: 16),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       elevation: 2,
//                     ),
//                     child: _isLoading
//                         ? SizedBox(
//                             height: 20,
//                             width: 20,
//                             child: CircularProgressIndicator(
//                               color: AppColors.white,
//                               strokeWidth: 2,
//                             ),
//                           )
//                         : Text(
//                             'Send OTP',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                   ),
//                 ),
//                 SizedBox(height: 30),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 20),
//                   child: RichText(
//                     textAlign: TextAlign.center,
//                     text: TextSpan(
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: AppColors.grey600,
//                         height: 1.5,
//                       ),
//                       children: [
//                         TextSpan(text: 'By continuing, you agree to our '),
//                         TextSpan(
//                           text: 'Terms of Service',
//                           style: TextStyle(
//                             color: AartisauColors.background,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         TextSpan(text: ' and '),
//                         TextSpan(
//                           text: 'Privacy Policy',
//                           style: TextStyle(
//                             color: AartisauColors.background,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 40),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

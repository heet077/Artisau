// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';

// class CameraOverlayScreen extends StatefulWidget {
//   final CameraDescription camera;
//   final String imageUrl;
//   const CameraOverlayScreen(
//       {super.key, required this.camera, required this.imageUrl});

//   @override
//   State<CameraOverlayScreen> createState() => _CameraOverlayScreenState();
// }

// class _CameraOverlayScreenState extends State<CameraOverlayScreen> {
//   late CameraController _controller;
//   late Future<void> _initializeControllerFuture;

//   // Position and appearance tracking
//   Offset _imagePosition = const Offset(100, 200);
//   double _imageSize = 200.0;
//   double _imageOpacity = 0.8;
//   double _imageRotation = 0.0;
//   bool _showControls = true;
//   bool _flipHorizontal = false;
//   bool _flipVertical = false;

//   // Variables for gesture handling
//   late Offset _initialFocalPoint;
//   late Offset _initialPosition;
//   late double _initialSize;
//   late double _initialRotation;

//   // Min and max constraints
//   static const double _minSize = 50.0;
//   static const double _maxSize = 400.0;
//   static const double _minOpacity = 0.1;
//   static const double _maxOpacity = 1.0;

//   @override
//   void initState() {
//     super.initState();
//     _controller = CameraController(
//       widget.camera,
//       ResolutionPreset.high,
//       enableAudio: false,
//     );
//     _initializeControllerFuture = _controller.initialize();
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   void _centerImage() {
//     setState(() {
//       final screenSize = MediaQuery.of(context).size;
//       _imagePosition = Offset(
//         (screenSize.width - _imageSize) / 2,
//         (screenSize.height - _imageSize) / 2,
//       );
//     });
//   }

//   void _resetImageProperties() {
//     setState(() {
//       _imagePosition = const Offset(100, 200);
//       _imageSize = 200.0;
//       _imageOpacity = 0.8;
//       _imageRotation = 0.0;
//       _flipHorizontal = false;
//       _flipVertical = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: FutureBuilder(
//         future: _initializeControllerFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.done) {
//             return Stack(
//               children: [
//                 // Full screen camera preview
//                 Positioned.fill(
//                   child: FittedBox(
//                     fit: BoxFit.cover,
//                     child: SizedBox(
//                       width: _controller.value.previewSize!.height,
//                       height: _controller.value.previewSize!.width,
//                       child: CameraPreview(_controller),
//                     ),
//                   ),
//                 ),

//                 // Draggable and scalable overlay image
//                 Positioned(
//                     left: _imagePosition.dx,
//                     top: _imagePosition.dy,
//                     child: GestureDetector(
//                       onScaleStart: (details) {
//                         // Store initial values for scaling and dragging
//                         _initialFocalPoint = details.focalPoint;
//                         _initialPosition = _imagePosition;
//                         _initialSize = _imageSize;
//                         _initialRotation = _imageRotation;
//                       },
//                       onScaleUpdate: (details) {
//                         setState(() {
//                           // Move
//                           final offsetDelta =
//                               details.focalPoint - _initialFocalPoint;
//                           _imagePosition = _initialPosition + offsetDelta;

//                           // Scale
//                           double newSize = _initialSize * details.scale;
//                           _imageSize = newSize.clamp(_minSize, _maxSize);

//                           // Rotate
//                           if (details.rotation != 0) {
//                             _imageRotation =
//                                 _initialRotation + details.rotation;
//                           }
//                         });
//                       },
//                       child: Transform(
//                         alignment: Alignment.center,
//                         transform: Matrix4.identity()
//                           ..rotateZ(_imageRotation)
//                           ..scale(_flipHorizontal ? -1.0 : 1.0,
//                               _flipVertical ? -1.0 : 1.0),
//                         child: Opacity(
//                           opacity: _imageOpacity,
//                           child: ClipRRect(
//                             borderRadius: BorderRadius.circular(8),
//                             child: Image.network(
//                               widget.imageUrl,
//                               width: _imageSize,
//                               height: _imageSize,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                         ),
//                       ),
//                     )),

//                 // Controls panel
//                 if (_showControls) ...[
//                   // Top controls bar
//                   Positioned(
//                     top: MediaQuery.of(context).padding.top + 10,
//                     left: 10,
//                     right: 10,
//                     child: Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.black.withOpacity(0.7),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Column(
//                         children: [
//                           // Size control
//                           Row(
//                             children: [
//                               const Icon(Icons.photo_size_select_large,
//                                   color: Colors.white, size: 20),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: Slider(
//                                   value: _imageSize,
//                                   min: _minSize,
//                                   max: _maxSize,
//                                   divisions: 35,
//                                   activeColor: Colors.blue,
//                                   inactiveColor: Colors.grey,
//                                   onChanged: (value) {
//                                     setState(() {
//                                       _imageSize = value;
//                                     });
//                                   },
//                                 ),
//                               ),
//                               Text('${_imageSize.round()}',
//                                   style: const TextStyle(
//                                       color: Colors.white, fontSize: 12)),
//                             ],
//                           ),

//                           // Opacity control
//                           Row(
//                             children: [
//                               const Icon(Icons.opacity,
//                                   color: Colors.white, size: 20),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: Slider(
//                                   value: _imageOpacity,
//                                   min: _minOpacity,
//                                   max: _maxOpacity,
//                                   divisions: 18,
//                                   activeColor: Colors.green,
//                                   inactiveColor: Colors.grey,
//                                   onChanged: (value) {
//                                     setState(() {
//                                       _imageOpacity = value;
//                                     });
//                                   },
//                                 ),
//                               ),
//                               Text('${(_imageOpacity * 100).round()}%',
//                                   style: const TextStyle(
//                                       color: Colors.white, fontSize: 12)),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                   // Bottom controls
//                   Positioned(
//                     bottom: 20,
//                     left: 10,
//                     right: 10,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                           vertical: 8, horizontal: 12),
//                       decoration: BoxDecoration(
//                         color: Colors.black.withOpacity(0.7),
//                         borderRadius: BorderRadius.circular(25),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           // Reset button
//                           _buildControlButton(
//                             icon: Icons.refresh,
//                             onPressed: _resetImageProperties,
//                             tooltip: 'Reset',
//                           ),

//                           // Center button
//                           _buildControlButton(
//                             icon: Icons.center_focus_strong,
//                             onPressed: _centerImage,
//                             tooltip: 'Center',
//                           ),

//                           // Rotate button
//                           _buildControlButton(
//                             icon: Icons.rotate_right,
//                             onPressed: () {
//                               setState(() {
//                                 _imageRotation += 0.5;
//                               });
//                             },
//                             tooltip: 'Rotate',
//                           ),

//                           // Flip horizontal
//                           _buildControlButton(
//                             icon: Icons.flip,
//                             onPressed: () {
//                               setState(() {
//                                 _flipHorizontal = !_flipHorizontal;
//                               });
//                             },
//                             tooltip: 'Flip H',
//                             isActive: _flipHorizontal,
//                           ),

//                           // Flip vertical
//                           _buildControlButton(
//                             icon: Icons.flip,
//                             onPressed: () {
//                               setState(() {
//                                 _flipVertical = !_flipVertical;
//                               });
//                             },
//                             tooltip: 'Flip V',
//                             isActive: _flipVertical,
//                             rotateIcon: true,
//                           ),

//                           // Capture button
//                           _buildControlButton(
//                             icon: Icons.camera_alt,
//                             onPressed: () async {
//                               try {
//                                 final image = await _controller.takePicture();
//                                 // Handle captured image here
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(
//                                       content:
//                                           Text('Photo saved: ${image.path}')),
//                                 );
//                               } catch (e) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                       content: Text('Error taking photo')),
//                                 );
//                               }
//                             },
//                             tooltip: 'Capture',
//                             backgroundColor: Colors.red,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],

//                 // Toggle controls visibility
//                 Positioned(
//                   top: MediaQuery.of(context).padding.top + 10,
//                   right: 10,
//                   child: FloatingActionButton(
//                     mini: true,
//                     backgroundColor: Colors.black.withOpacity(0.7),
//                     onPressed: () {
//                       setState(() {
//                         _showControls = !_showControls;
//                       });
//                     },
//                     child: Icon(
//                       _showControls ? Icons.visibility_off : Icons.visibility,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),

//                 // Image info overlay
//                 if (_showControls)
//                   Positioned(
//                     top: MediaQuery.of(context).padding.top + 120,
//                     right: 10,
//                     child: Container(
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: Colors.black.withOpacity(0.7),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text('Size: ${_imageSize.round()}px',
//                               style: const TextStyle(
//                                   color: Colors.white, fontSize: 10)),
//                           Text('Opacity: ${(_imageOpacity * 100).round()}%',
//                               style: const TextStyle(
//                                   color: Colors.white, fontSize: 10)),
//                           Text('Rotation: ${(_imageRotation * 57.3).round()}°',
//                               style: const TextStyle(
//                                   color: Colors.white, fontSize: 10)),
//                         ],
//                       ),
//                     ),
//                   ),
//               ],
//             );
//           } else {
//             return const Center(child: CircularProgressIndicator());
//           }
//         },
//       ),
//     );
//   }

//   Widget _buildControlButton({
//     required IconData icon,
//     required VoidCallback onPressed,
//     required String tooltip,
//     bool isActive = false,
//     bool rotateIcon = false,
//     Color? backgroundColor,
//   }) {
//     return Tooltip(
//       message: tooltip,
//       child: GestureDetector(
//         onTap: onPressed,
//         child: Container(
//           width: 45,
//           height: 45,
//           decoration: BoxDecoration(
//             color: backgroundColor ??
//                 (isActive ? Colors.blue : Colors.white.withOpacity(0.9)),
//             borderRadius: BorderRadius.circular(22.5),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.2),
//                 blurRadius: 4,
//                 offset: const Offset(1, 1),
//               ),
//             ],
//           ),
//           child: Transform.rotate(
//             angle: rotateIcon ? 1.5708 : 0, // 90 degrees for vertical flip icon
//             child: Icon(
//               icon,
//               color: backgroundColor != null
//                   ? Colors.white
//                   : (isActive ? Colors.white : Colors.black87),
//               size: 20,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

class SlideToStart extends StatefulWidget {
  final VoidCallback onSlideComplete;
  final String text;

  const SlideToStart(
      {super.key, required this.onSlideComplete, required this.text});

  @override
  State<SlideToStart> createState() => _SlideToStartState();
}

class _SlideToStartState extends State<SlideToStart> {
  double dragPosition = 0.0;
  bool completed = false;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width - 60;

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        if (completed) return;
        setState(() {
          dragPosition += details.delta.dx;
          dragPosition = dragPosition.clamp(0.0, width - 60);
        });
      },
      onHorizontalDragEnd: (_) {
        if (dragPosition > width * 0.6) {
          setState(() {
            dragPosition = width - 60;
            completed = true;
          });
          Future.delayed(const Duration(milliseconds: 300), () {
            widget.onSlideComplete();
          });
        } else {
          setState(() => dragPosition = 0.0);
        }
      },
      child: Stack(
        children: [
          Container(
            height: 80,
            width: width,
            decoration: BoxDecoration(
              color: Colors.grey.shade500,
              borderRadius: BorderRadius.circular(50),
            ),
            alignment: Alignment.center,
            child: Text(
              completed ? 'Get Started' : widget.text,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Positioned(
            left: dragPosition,
            child: Container(
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black12),
              ),
              child: const Icon(Icons.arrow_forward, size: 28),
            ),
          ),
          if (!completed)
            Positioned(
              right: 20,
              top: 0,
              bottom: 0,
              child: const Icon(Icons.double_arrow, color: Colors.black45),
            ),
        ],
      ),
    );
  }
}

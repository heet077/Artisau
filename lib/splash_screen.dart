import 'package:aartisau/auth/view/login_bottom_sheet.dart';
import 'package:aartisau/bottom_nav_bar.dart';
import 'package:aartisau/slide_to_start.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth/provider/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _logoJump;

  late AnimationController _subTextController;
  late Animation<double> _subTextFade;

  late AnimationController _taglineController;
  late Animation<Offset> _taglineSlide;

  late AnimationController _sliderController;
  late Animation<double> _sliderFade;

  bool _authCheckCompleted = false;

  @override
  void initState() {
    super.initState();

    // Logo jump animation (bounce effect)
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _logoJump = TweenSequence([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -100.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -60.0, end: 0.0)
            .chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_logoController);

    // Subtext fade (Handrafted Handcrafted)
    _subTextController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _subTextFade = CurvedAnimation(
      parent: _subTextController,
      curve: Curves.easeIn,
    );

    // Tagline slide (Created by you...)
    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _taglineSlide = Tween<Offset>(
      begin: const Offset(-1.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _taglineController,
      curve: Curves.easeOut,
    ));

    // Slider fade
    _sliderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _sliderFade = CurvedAnimation(
      parent: _sliderController,
      curve: Curves.easeIn,
    );

    _startAnimations();
    _checkAuthenticationStatus();
  }

  Future<void> _startAnimations() async {
    await _logoController.forward();
    await _subTextController.forward();
    await _taglineController.forward();
    await _sliderController.forward();
  }

  Future<void> _checkAuthenticationStatus() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await auth.tryAutoLogin();

    if (mounted) {
      setState(() {
        _authCheckCompleted = true;
      });
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _subTextController.dispose();
    _taglineController.dispose();
    _sliderController.dispose();
    super.dispose();
  }

  void _onSlideCompleted() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    if (auth.isAuthenticated) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => BottomNavBar()),
      );
    } else {
      showLoginBottomSheet(context);
    }
  }

  String _getSlideText() {
    if (!_authCheckCompleted) {
      return 'Loading...';
    }
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return auth.isAuthenticated ? 'Go to Home' : 'Slide to Login';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, auth, child) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),

                  // Logo with jump animation
                  AnimatedBuilder(
                    animation: _logoJump,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _logoJump.value),
                        child: Column(
                          children: [
                            Image.asset('assets/icons/aartisau.png',
                                height: 100),
                            FadeTransition(
                              opacity: _subTextFade,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text(
                                    'Handrafted  ',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 16),
                                  ),
                                  Image(
                                    image: AssetImage('assets/logos/tilda.png'),
                                    height: 16,
                                  ),
                                  Text(
                                    '  Handcrafted',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  Spacer(),

                  // Slide to Start
                  FadeTransition(
                    opacity: _sliderFade,
                    child: SlideToStart(
                      onSlideComplete: _onSlideCompleted,
                      text: _getSlideText(),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Tagline slide in from left
                  SlideTransition(
                    position: _taglineSlide,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        _authCheckCompleted
                            ? 'Created by you,\nCrafted by us'
                            : 'Loading...',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26, // Bigger font
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

void showLoginBottomSheet(BuildContext context) {
  showModalBottomSheet(
    useSafeArea: true,
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    backgroundColor: Colors.white,
    builder: (context) => const LoginBottomSheet(),
  );
}

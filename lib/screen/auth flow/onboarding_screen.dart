import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../utils/app_textstyle.dart';
import 'signin_screen.dart';

class _Item {
  final String image, title, description;
  _Item(this.image, this.title, this.description);
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  final _items = [
    _Item('assets/images/intro.png', 'Discover Latest Trends',
        'Explore the newest fashion trends and find your unique style.'),
    _Item('assets/images/intro1.png', 'Quality Products',
        'Shop premium quality products from top brands worldwide.'),
    _Item('assets/images/intro2.png', 'Easy Shopping',
        'Simple and secure shopping experience at your fingertips.'),
  ];

  void _done() {
    GetStorage().write('isFirstTime', false);
    Get.offAll(() => SignInScreen());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(children: [
        PageView.builder(
          controller: _ctrl,
          itemCount: _items.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (ctx, i) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(_items[i].image,
                  height: MediaQuery.of(ctx).size.height * 0.4,
                  errorBuilder: (_, __, ___) => Container(
                      height: MediaQuery.of(ctx).size.height * 0.4,
                      color: Theme.of(ctx).primaryColor.withOpacity(0.1),
                      child: Icon(Icons.shopping_bag_outlined,
                          size: 120, color: Theme.of(ctx).primaryColor))),
              const SizedBox(height: 40),
              Text(_items[i].title,
                  textAlign: TextAlign.center,
                  style: AppTextstyle.withColor(AppTextstyle.h1,
                      isDark ? Colors.white : Colors.black)),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(_items[i].description,
                    textAlign: TextAlign.center,
                    style: AppTextstyle.withColor(AppTextstyle.bodymedium,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!)),
              ),
            ],
          ),
        ),

        // Dots
        Positioned(
          bottom: 90,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _items.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: _page == i ? 24 : 8,
                decoration: BoxDecoration(
                  color: _page == i
                      ? Theme.of(context).primaryColor
                      : Colors.grey[400],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),

        // Buttons
        Positioned(
          bottom: 24,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _done,
                child: Text('Skip',
                    style: AppTextstyle.withColor(AppTextstyle.bodymedium,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!)),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_page < _items.length - 1) {
                    _ctrl.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut);
                  } else {
                    _done();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _page < _items.length - 1 ? 'Next' : 'Get Started',
                  style: AppTextstyle.withColor(
                      AppTextstyle.buttonmedium, Colors.white),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

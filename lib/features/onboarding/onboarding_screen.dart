import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'Welcome to Trade Terminal',
      description: 'Automated futures trading with professional-grade risk management',
      icon: Icons.rocket_launch,
      color: Colors.blue,
    ),
    OnboardingPage(
      title: '⚠️ Risk Disclosure',
      description: 'Trading futures involves substantial risk of loss. '
          'Only trade with capital you can afford to lose. '
          'Past performance does not guarantee future results.',
      icon: Icons.warning_amber,
      color: Colors.orange,
      isWarning: true,
    ),
    OnboardingPage(
      title: 'Multi-Instrument Trading',
      description: 'Trade multiple futures contracts simultaneously. '
          'Enable/disable instruments in Settings → Instruments.',
      icon: Icons.candlestick_chart,
      color: Colors.green,
    ),
    OnboardingPage(
      title: 'Automated Strategy',
      description: 'EMA crossover strategy monitors markets 24/7. '
          'Generates signals and executes trades automatically.',
      icon: Icons.auto_awesome,
      color: Colors.purple,
    ),
    OnboardingPage(
      title: 'Risk Management',
      description: 'Configure stop loss, take profit, and daily limits. '
          'System automatically enforces risk parameters.',
      icon: Icons.security,
      color: Colors.red,
    ),
    OnboardingPage(
      title: 'Demo Mode',
      description: 'Start in DEMO MODE to test without risk. '
          'Switch to live mode only when ready and confident.',
      icon: Icons.videogame_asset,
      color: Colors.teal,
    ),
    OnboardingPage(
      title: 'NinjaTrader Integration',
      description: 'Connect to NinjaTrader via CrossTrade webhook. '
          'Ensure NinjaTrader is running before starting automation.',
      icon: Icons.link,
      color: Colors.indigo,
    ),
    OnboardingPage(
      title: 'Ready to Start',
      description: 'Review settings, enable instruments, and start trading. '
          'Monitor performance and adjust as needed.',
      icon: Icons.check_circle,
      color: Colors.green,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(_pages[index]);
                },
              ),
            ),
            _buildIndicators(),
            _buildButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            page.icon,
            size: 120,
            color: page.color,
          ),
          const SizedBox(height: 40),
          Text(
            page.title,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: page.isWarning ? Colors.orange : null,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text(
            page.description,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          if (page.isWarning) ...[
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange),
              ),
              child: const Text(
                'By continuing, you acknowledge that you understand '
                'the risks involved in futures trading.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIndicators() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          _pages.length,
          (index) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: _currentPage == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: _currentPage == index
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButtons() {
    final isLastPage = _currentPage == _pages.length - 1;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage > 0)
            TextButton(
              onPressed: () {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: const Text('Back'),
            )
          else
            const SizedBox(width: 80),
          TextButton(
            onPressed: () async {
              await _markOnboardingComplete();
              widget.onComplete();
            },
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () {
              if (isLastPage) {
                _markOnboardingComplete().then((_) => widget.onComplete());
              } else {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            child: Text(isLastPage ? 'Get Started' : 'Next'),
          ),
        ],
      ),
    );
  }

  Future<void> _markOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isWarning;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.isWarning = false,
  });
}

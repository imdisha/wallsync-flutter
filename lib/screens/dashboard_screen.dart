import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'housing_market_screen.dart';
import 'financial_events_screen.dart';
import 'japan_economy_screen.dart';
import 'chinese_economy_screen.dart';
import 'bond_markets_screen.dart';
import 'earnings_today_screen.dart';
import 'earnings_yesterday_screen.dart';
import 'favorites_screen.dart';
import 'about_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildCurvedHeader(context),
            Expanded(
              child: _buildModulesGrid(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurvedHeader(BuildContext context) {
    return ClipPath(
      clipper: _CurvedHeaderClipper(),
      child: Container(
        height: 200,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6366F1), // Indigo
              Color(0xFF8B5CF6), // Purple
              Color(0xFFA78BFA), // Light purple
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
            children: [
            // Decorative circles
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
          ),
        ),
      ),
            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                            padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                ),
                child: const Icon(
                              Icons.analytics_outlined,
                  color: Colors.white,
                              size: 28,
                ),
              ),
                          const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WallSync',
                    style: GoogleFonts.inter(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                      color: Colors.white,
                                  letterSpacing: -1,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.2),
                                      offset: const Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                    ),
                  ),
                              const SizedBox(height: 4),
                  Text(
                                'Investment Intelligence Hub',
                    style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withOpacity(0.9),
                                  letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildHeaderIconButton(
                            context,
                            icon: Icons.info_outline_rounded,
                            onPressed: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder: (context, animation, _) =>
                                      const AboutScreen(),
                                  transitionsBuilder:
                                      (context, animation, secondaryAnimation, child) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0.0, 0.1),
                                          end: Offset.zero,
                                        ).animate(CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOutCubic,
                                        )),
                                        child: child,
                                      ),
                                    );
                                  },
                                  transitionDuration:
                                      const Duration(milliseconds: 300),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          _buildHeaderIconButton(
                            context,
                            icon: Icons.logout_outlined,
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isLoggedIn', false);
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => const LoginScreen(),
                                  ),
                );
              }
            },
          ),
        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderIconButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onPressed,
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(),
      ),
    );
  }

  Widget _buildModulesGrid(BuildContext context) {
    final modules = [
      _ModuleItem(
        title: 'USA Housing Market',
        subtitle: 'Latest housing market updates',
        icon: Icons.home_rounded,
        gradient: [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
        screen: const HousingMarketScreen(),
      ),
      _ModuleItem(
        title: 'Financial Events',
        subtitle: 'Today\'s key financial events',
        icon: Icons.event_rounded,
        gradient: [const Color(0xFF8B5CF6), const Color(0xFFA78BFA)],
        screen: const FinancialEventsScreen(),
      ),
      _ModuleItem(
        title: 'Japan Economy',
        subtitle: 'Japanese economic news',
        icon: Icons.language_rounded,
        gradient: [const Color(0xFFEC4899), const Color(0xFFF472B6)],
        screen: const JapanEconomyScreen(),
      ),
      _ModuleItem(
        title: 'Chinese Economy',
        subtitle: 'China economic developments',
        icon: Icons.business_rounded,
        gradient: [const Color(0xFFF59E0B), const Color(0xFFFBBF24)],
        screen: const ChineseEconomyScreen(),
      ),
      _ModuleItem(
        title: 'Bond Markets',
        subtitle: 'Global bond market insights',
        icon: Icons.show_chart_rounded,
        gradient: [const Color(0xFF10B981), const Color(0xFF34D399)],
        screen: const BondMarketsScreen(),
      ),
      _ModuleItem(
        title: 'Earnings Today',
        subtitle: 'Companies reporting today',
        icon: Icons.access_time_rounded,
        gradient: [const Color(0xFF06B6D4), const Color(0xFF22D3EE)],
        screen: const EarningsTodayScreen(),
      ),
      _ModuleItem(
        title: 'Earnings Yesterday',
        subtitle: 'Yesterday\'s earnings results',
        icon: Icons.history_rounded,
        gradient: [const Color(0xFF64748B), const Color(0xFF94A3B8)],
        screen: const EarningsYesterdayScreen(),
      ),
      _ModuleItem(
        title: 'My Favorites',
        subtitle: 'Your saved articles',
        icon: Icons.favorite_rounded,
        gradient: [const Color(0xFFEF4444), const Color(0xFFF87171)],
        screen: const FavoritesScreen(),
      ),
      _ModuleItem(
        title: 'About',
        subtitle: 'App information',
        icon: Icons.info_rounded,
        gradient: [const Color(0xFF6B7280), const Color(0xFF9CA3AF)],
        screen: const AboutScreen(),
        ),
    ];

    return _HorizontalSlideView(modules: modules);
  }
}

class _CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _ModuleItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final Widget screen;

  _ModuleItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.screen,
  });
}

class _HorizontalSlideView extends StatefulWidget {
  final List<_ModuleItem> modules;

  const _HorizontalSlideView({required this.modules});

  @override
  State<_HorizontalSlideView> createState() => _HorizontalSlideViewState();
}

class _HorizontalSlideViewState extends State<_HorizontalSlideView> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
    _pageController.addListener(() {
      final next = _pageController.page?.round() ?? 0;
      if (_currentPage != next) {
        setState(() {
          _currentPage = next;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.modules.length,
            itemBuilder: (context, index) {
              return _SlideCard(
                module: widget.modules[index],
                index: index,
                isActive: index == _currentPage,
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        _buildPageIndicator(),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.modules.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: index == _currentPage ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            gradient: index == _currentPage
                ? const LinearGradient(
                    colors: [
                      Color(0xFF6366F1),
                      Color(0xFF8B5CF6),
                    ],
                  )
                : null,
            color: index == _currentPage
                ? null
                : const Color(0xFF6366F1).withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

class _SlideCard extends StatefulWidget {
  final _ModuleItem module;
  final int index;
  final bool isActive;

  const _SlideCard({
    required this.module,
    required this.index,
    required this.isActive,
  });

  @override
  State<_SlideCard> createState() => _SlideCardState();
}

class _SlideCardState extends State<_SlideCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    
    if (widget.isActive) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(_SlideCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _controller.forward();
    } else if (!widget.isActive && oldWidget.isActive) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToScreen() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.module.screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;

          var tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );

          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (widget.index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.9 + (0.1 * value),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
              child: AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(32),
                        onTap: _navigateToScreen,
                        splashColor: widget.module.gradient[0].withOpacity(0.3),
                        highlightColor: widget.module.gradient[0].withOpacity(0.1),
      child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
                              colors: widget.module.gradient,
          ),
                            borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
                                color: widget.module.gradient[0].withOpacity(0.4),
                                blurRadius: widget.isActive ? 30 : 15,
                                offset: Offset(0, widget.isActive ? 12 : 6),
                                spreadRadius: widget.isActive ? 2 : 0,
            ),
          ],
        ),
        child: Padding(
                            padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                                  padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                ),
                child: Icon(
                                    widget.module.icon,
                                    size: 48,
                  color: Colors.white,
                ),
              ),
                                const Spacer(),
              Text(
                                  widget.module.title,
                style: GoogleFonts.inter(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                  color: Colors.white,
                                    letterSpacing: -1,
                                    height: 1.2,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.3),
                                        offset: const Offset(0, 2),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  widget.module.subtitle,
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withOpacity(0.9),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 3,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 16,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                  ],
              ),
            ],
          ),
        ),
      ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}


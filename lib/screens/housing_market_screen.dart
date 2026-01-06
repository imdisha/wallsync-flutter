import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/perplexity_service.dart';
import '../services/database_service.dart';
import '../services/favorites_service.dart';
import '../utils/response_parser.dart';
import '../models/news_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class HousingMarketScreen extends StatefulWidget {
  const HousingMarketScreen({super.key});

  @override
  State<HousingMarketScreen> createState() => _HousingMarketScreenState();
}

class _HousingMarketScreenState extends State<HousingMarketScreen>
    with SingleTickerProviderStateMixin {
  final _perplexityService = PerplexityService();
  final _dbService = DatabaseService.instance;
  final PageController _pageController = PageController();
  late TabController _tabController;
  List<NewsItem> _news = [];
  List<NewsItem> _filteredNews = [];
  bool _isLoading = false;
  String? _error;
  int _currentIndex = 0;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging &&
          _tabController.index != _currentIndex) {
        _pageController.animateToPage(
          _tabController.index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
    _loadData();
  }

  void _updateTabController(int length) {
    if (_tabController.length != length) {
      _tabController.dispose();
      _tabController = TabController(length: length, vsync: this);
      _tabController.addListener(() {
        if (!_tabController.indexIsChanging &&
            _tabController.index != _currentIndex) {
          _pageController.animateToPage(
            _tabController.index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterNews(String query) {
    setState(() {
      _searchQuery = query.toLowerCase().trim();
      if (_searchQuery.isEmpty) {
        _filteredNews = _news;
      } else {
        _filteredNews = _news.where((item) {
          return item.title.toLowerCase().contains(_searchQuery) ||
              item.description.toLowerCase().contains(_searchQuery);
        }).toList();
      }
      if (_filteredNews.isNotEmpty) {
        _updateTabController(_filteredNews.length);
        _currentIndex = 0;
        _pageController.jumpToPage(0);
      }
    });
  }

  Future<void> _loadData() async {
    print('Starting to load housing market data...');
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Check cache first
      final cachedData = await _dbService.getCachedData('housing_market');
      if (cachedData != null && cachedData.isNotEmpty) {
        print('Found cached data: ${cachedData.substring(0, 100)}...');
        final parsed = ResponseParser.parseHousingMarketNews(cachedData);
        print('Parsed ${parsed.length} items from cache');
        setState(() {
          _news = parsed;
          _filteredNews = parsed;
          _isLoading = parsed.isEmpty;
        });
      }

      // Fetch fresh data
      print('Fetching fresh data from API...');
      final response = await _perplexityService.getUSAHousingMarketNews();
      print('Got API response: ${response.substring(0, 100)}...');
      await _dbService.cacheData('housing_market', response);
      final parsed = ResponseParser.parseHousingMarketNews(response);
      print('Parsed ${parsed.length} items from API response');

      setState(() {
        _news = parsed;
        _filteredNews = parsed;
        _isLoading = false;
        if (parsed.isNotEmpty) {
          _updateTabController(parsed.length);
        }
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              if (!_isLoading && _news.isNotEmpty && _error == null) ...[
                _buildSearchBar(),
                _buildTabBar(),
              ],
              Expanded(
                child: _isLoading && _news.isEmpty
                    ? _buildLoadingState()
                    : _error != null && _news.isEmpty
                        ? _buildErrorState()
                        : _buildTabView(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'Back',
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.home_outlined,
                    size: 20,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'USA Housing Market',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          _isLoading
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.primary,
                      ),
                    ),
                  ),
                )
              : IconButton(
                  icon: Icon(Icons.refresh_outlined,
                      color: colorScheme.onSurfaceVariant),
                  onPressed: _loadData,
                  tooltip: 'Refresh',
                ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterNews,
        decoration: InputDecoration(
          hintText: 'Search news by title or description...',
          hintStyle: GoogleFonts.inter(
            color: colorScheme.onSurfaceVariant.withOpacity(0.6),
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colorScheme.onSurfaceVariant,
            size: 22,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear_rounded,
                    color: colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    _filterNews('');
                  },
                  tooltip: 'Clear',
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        style: GoogleFonts.inter(
          fontSize: 14,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    final displayNews = _searchQuery.isEmpty ? _news : _filteredNews;
    if (displayNews.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 60,
      color: Theme.of(context).colorScheme.surface,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade400, Colors.blue.shade600],
          ),
          borderRadius: BorderRadius.circular(25),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(8),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey.shade600,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        tabs: displayNews.asMap().entries.map((entry) {
          final index = entry.key;
          return Tab(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _currentIndex == index
                      ? Colors.transparent
                      : Colors.grey.shade300,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _currentIndex == index
                          ? Colors.white.withOpacity(0.3)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.article,
                      size: 14,
                      color: _currentIndex == index
                          ? Colors.white
                          : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Article ${index + 1}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTabView() {
    final displayNews = _searchQuery.isEmpty ? _news : _filteredNews;

    if (_searchQuery.isNotEmpty && _filteredNews.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: Theme.of(context)
                  .colorScheme
                  .onSurfaceVariant
                  .withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No results found',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try different keywords',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (displayNews.isEmpty) {
      return Center(
        child: Text(
          'No news available',
          style: GoogleFonts.inter(fontSize: 16),
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      onPageChanged: (index) {
        setState(() => _currentIndex = index);
        _tabController.animateTo(index);
      },
      itemCount: displayNews.length,
      itemBuilder: (context, index) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(20 * (1 - value), 0),
                child: _buildNewsCard(displayNews[index], index + 1),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return const AppLoadingWidget(
      message: 'Loading news...',
      subtitle: 'Fetching latest updates',
    );
  }

  Widget _buildErrorState() {
    return AppErrorWidget(
      errorMessage: _error,
      onRetry: _loadData,
      title: 'Failed to Load Data',
      description: 'Unable to fetch news from the server.',
    );
  }

  Widget _buildNewsCard(NewsItem item, int number) {
    return _NewsCardWithFavorite(
      item: item,
      number: number,
      news: _news,
      currentIndex: _currentIndex,
      totalCount: _news.length,
    );
  }
}

class _NewsCardWithFavorite extends StatefulWidget {
  final NewsItem item;
  final int number;
  final List<NewsItem> news;
  final int currentIndex;
  final int totalCount;

  const _NewsCardWithFavorite({
    required this.item,
    required this.number,
    required this.news,
    required this.currentIndex,
    required this.totalCount,
  });

  @override
  State<_NewsCardWithFavorite> createState() => _NewsCardWithFavoriteState();
}

class _NewsCardWithFavoriteState extends State<_NewsCardWithFavorite> {
  bool _isFavorite = false;
  bool _isLoadingFavorite = true;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    final isFav = await FavoritesService.isNewsFavorite(widget.item);
    setState(() {
      _isFavorite = isFav;
      _isLoadingFavorite = false;
    });
  }

  Future<void> _toggleFavorite() async {
    setState(() => _isLoadingFavorite = true);
    if (_isFavorite) {
      await FavoritesService.removeFavoriteNews(widget.item);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Removed from favorites'),
            backgroundColor: Colors.pink.shade600,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      await FavoritesService.addFavoriteNews(widget.item);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Added to favorites'),
            backgroundColor: Colors.pink.shade600,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
    await _checkFavorite();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Transform.scale(
            scale: 0.9 + (0.1 * value),
            child: Opacity(
              opacity: value,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.15),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF6366F1),
                                    Color(0xFF8B5CF6),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF6366F1)
                                        .withOpacity(0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.article,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'News Article',
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: _isLoadingFavorite
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      _isFavorite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: _isFavorite
                                          ? Colors.pink.shade600
                                          : Colors.grey.shade400,
                                      size: 24,
                                    ),
                              onPressed:
                                  _isLoadingFavorite ? null : _toggleFavorite,
                              tooltip: _isFavorite
                                  ? 'Remove from favorites'
                                  : 'Add to favorites',
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.swipe_left,
                                size: 20,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Text(
                          widget.item.title.trim().isNotEmpty
                              ? widget.item.title.trim()
                              : 'No title available',
                          style: GoogleFonts.inter(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Colors.grey.shade900,
                            height: 1.3,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: 80,
                          height: 4,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF6366F1),
                                Color(0xFF8B5CF6),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF6366F1).withOpacity(0.1),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            widget.item.description.trim().isNotEmpty
                                ? widget.item.description.trim()
                                : 'No description available',
                            style: GoogleFonts.inter(
                              fontSize: 17,
                              color: Colors.grey.shade800,
                              height: 1.8,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(widget.totalCount, (index) {
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: index == widget.currentIndex ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: index == widget.currentIndex
                                    ? const Color(0xFF6366F1)
                                    : const Color(0xFF6366F1).withOpacity(0.3),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          }),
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
    );
  }
}

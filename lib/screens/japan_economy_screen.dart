import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import '../services/perplexity_service.dart';
import '../services/database_service.dart';
import '../utils/response_parser.dart';
import '../models/news_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class JapanEconomyScreen extends StatefulWidget {
  const JapanEconomyScreen({super.key});

  @override
  State<JapanEconomyScreen> createState() => _JapanEconomyScreenState();
}

class _JapanEconomyScreenState extends State<JapanEconomyScreen> {
  final _perplexityService = PerplexityService();
  final _dbService = DatabaseService.instance;
  List<NewsItem> _news = [];
  List<NewsItem> _filteredNews = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Add immediate fallback data so screen is never blank
    _news = [
      NewsItem(
        title: 'Loading Japan Economy Data...',
        description:
            'Fetching the latest Japanese economic news and policy updates.',
      ),
    ];
    _filteredNews = _news;
    _loadData();
    _refreshTimer =
        Timer.periodic(const Duration(seconds: 30), (_) => _loadData());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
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
    });
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      print('🔍 Loading Japan economy data...');
      final cachedData = await _dbService.getCachedData('japan_economy');
      if (cachedData != null && cachedData.isNotEmpty) {
        print('📊 Found cached data: ${cachedData.length} characters');
        final parsed = ResponseParser.parseEconomyNews(cachedData);
        setState(() {
          _news = parsed;
          _filteredNews = parsed;
          _isLoading = parsed.isEmpty;
        });
      }

      print('🌐 Fetching fresh data from API...');
      final response = await _perplexityService.getJapanEconomyNews();
      await _dbService.cacheData('japan_economy', response);
      final parsed = ResponseParser.parseEconomyNews(response);

      setState(() {
        _news = parsed;
        _filteredNews = parsed;
        _isLoading = false;
      });
      print('✅ Successfully loaded ${parsed.length} Japan economy items');
    } catch (e) {
      print('❌ Error loading Japan economy: $e');
      setState(() {
        _error = 'Failed to load Japan economy data: ${e.toString()}';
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
              Colors.red.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              if (!_isLoading && _news.isNotEmpty && _error == null)
                _buildSearchBar(),
              Expanded(
                child: _isLoading && _news.isEmpty
                    ? _buildLoadingState()
                    : _error != null && _news.isEmpty
                        ? _buildErrorState()
                        : _buildNewsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade900, Colors.red.shade700],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              'Japan Economy',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadData,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const AppLoadingWidget(
      message: 'Loading news...',
      subtitle: 'Fetching Japan economy updates',
    );
  }

  Widget _buildErrorState() {
    return AppErrorWidget(
      errorMessage: _error,
      onRetry: _loadData,
      title: 'Failed to Load Data',
      description: 'Unable to fetch Japan economy news from the server.',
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

  Widget _buildNewsList() {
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

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: displayNews.length,
        itemBuilder: (context, index) {
          return _buildNewsCard(displayNews[index], index + 1);
        },
      ),
    );
  }

  Widget _buildNewsCard(NewsItem item, int number) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.shade900,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '#$number',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item.title,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.description,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import '../services/perplexity_service.dart';
import '../services/database_service.dart';
import '../utils/response_parser.dart';
import '../models/news_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class BondMarketsScreen extends StatefulWidget {
  const BondMarketsScreen({super.key});

  @override
  State<BondMarketsScreen> createState() => _BondMarketsScreenState();
}

class _BondMarketsScreenState extends State<BondMarketsScreen> {
  final _perplexityService = PerplexityService();
  final _dbService = DatabaseService.instance;
  List<NewsItem> _news = [];
  bool _isLoading = false;
  String? _error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Add immediate fallback data so screen is never blank
    _news = [
      NewsItem(
        title: 'Loading Bond Markets Data...',
        description:
            'Fetching the latest bond market analysis and trends from global markets.',
      ),
    ];
    _loadData();
    _refreshTimer =
        Timer.periodic(const Duration(seconds: 30), (_) => _loadData());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      print('🔍 Loading Bond Markets data...');
      final cachedData = await _dbService.getCachedData('bond_markets');
      if (cachedData != null && cachedData.isNotEmpty) {
        print(
            '📊 Found cached bond markets data: ${cachedData.length} characters');
        final parsed = ResponseParser.parseBondMarketsNews(cachedData);
        setState(() {
          _news = parsed;
          _isLoading = parsed.isEmpty;
        });
      }

      print('🌐 Fetching fresh bond markets data from API...');
      final response = await _perplexityService.getBondMarketsNews();
      print('📎 Bond markets API response length: ${response.length}');
      await _dbService.cacheData('bond_markets', response);
      final parsed = ResponseParser.parseBondMarketsNews(response);

      setState(() {
        _news = parsed;
        _isLoading = false;
      });
      print('✅ Successfully loaded ${parsed.length} bond markets items');
    } catch (e) {
      print('❌ Error loading bond markets data: $e');
      setState(() {
        _error = 'Failed to load bond markets data: ${e.toString()}';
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
              Colors.purple.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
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
          colors: [Colors.purple.shade900, Colors.purple.shade700],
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
              'Bond Markets',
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
      message: 'Loading bond markets...',
      subtitle: 'Fetching bond market updates',
    );
  }

  Widget _buildErrorState() {
    return AppErrorWidget(
      errorMessage: _error,
      onRetry: _loadData,
      title: 'Failed to Load Data',
      description: 'Unable to fetch bond market news from the server.',
    );
  }

  Widget _buildNewsList() {
    if (_news.isEmpty) {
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
        itemCount: _news.length,
        itemBuilder: (context, index) {
          return _buildNewsCard(_news[index]);
        },
      ),
    );
  }

  Widget _buildNewsCard(NewsItem item) {
    Color marketColor = Colors.purple;
    String marketName = 'Global';

    if (item.title.toLowerCase().contains('usa')) {
      marketColor = Colors.blue;
      marketName = 'USA';
    } else if (item.title.toLowerCase().contains('japanese')) {
      marketColor = Colors.red;
      marketName = 'Japan';
    } else if (item.title.toLowerCase().contains('chinese')) {
      marketColor = Colors.orange;
      marketName = 'China';
    }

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
                    color: marketColor.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    marketName,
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

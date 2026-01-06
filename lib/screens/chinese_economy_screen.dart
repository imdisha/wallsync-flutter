import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/perplexity_service.dart';
import '../services/database_service.dart';
import '../utils/response_parser.dart';
import '../models/news_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import 'dart:async';

class ChineseEconomyScreen extends StatefulWidget {
  const ChineseEconomyScreen({super.key});

  @override
  State<ChineseEconomyScreen> createState() => _ChineseEconomyScreenState();
}

class _ChineseEconomyScreenState extends State<ChineseEconomyScreen> {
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
        title: 'Loading Chinese Economy Data...',
        description:
            'Fetching the latest Chinese economic news and developments from our sources.',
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
      print('🔍 Loading Chinese economy data...');
      final cachedData = await _dbService.getCachedData('chinese_economy');
      if (cachedData != null && cachedData.isNotEmpty) {
        print(
            '📊 Found cached Chinese economy data: ${cachedData.length} characters');
        final parsed = ResponseParser.parseEconomyNews(cachedData);
        setState(() {
          _news = parsed;
          _isLoading = parsed.isEmpty;
        });
      }

      print('🌐 Fetching fresh Chinese economy data from API...');
      final response = await _perplexityService.getChineseEconomyNews();
      print('📎 Chinese economy API response length: ${response.length}');
      await _dbService.cacheData('chinese_economy', response);
      final parsed = ResponseParser.parseEconomyNews(response);

      setState(() {
        _news = parsed;
        _isLoading = false;
      });
      print('✅ Successfully loaded ${parsed.length} Chinese economy items');
    } catch (e) {
      print('❌ Error loading Chinese economy data: $e');
      setState(() {
        _error = 'Failed to load Chinese economy data: ${e.toString()}';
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
              Colors.orange.shade50,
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
          colors: [Colors.orange.shade900, Colors.orange.shade700],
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
              'Chinese Economy',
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
      subtitle: 'Fetching Chinese economy updates',
    );
  }

  Widget _buildErrorState() {
    return AppErrorWidget(
      errorMessage: _error,
      onRetry: _loadData,
      title: 'Failed to Load Data',
      description: 'Unable to fetch Chinese economy news from the server.',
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
          return _buildNewsCard(_news[index], index + 1);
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
                    color: Colors.orange.shade900,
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

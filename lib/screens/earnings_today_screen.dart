import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/perplexity_service.dart';
import '../services/database_service.dart';
import '../utils/response_parser.dart';
import '../models/earning_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import 'dart:async';

class EarningsTodayScreen extends StatefulWidget {
  const EarningsTodayScreen({super.key});

  @override
  State<EarningsTodayScreen> createState() => _EarningsTodayScreenState();
}

class _EarningsTodayScreenState extends State<EarningsTodayScreen> {
  final _perplexityService = PerplexityService();
  final _dbService = DatabaseService.instance;
  List<Earning> _earnings = [];
  bool _isLoading = false;
  String? _error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Add immediate fallback data so screen is never blank
    _earnings = [
      Earning(
        companyName: 'Loading Earnings Data...',
        time: 'Today',
        result: 'Fetching today\'s earnings reports and schedules',
        revenue: 'Loading...',
        earningsPerShare: 'Loading...',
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
      print('🔍 Loading Earnings Today data...');
      final cachedData = await _dbService.getCachedData('earnings_today');
      if (cachedData != null && cachedData.isNotEmpty) {
        print(
            '📊 Found cached earnings today data: ${cachedData.length} characters');
        final parsed = ResponseParser.parseEarningsToday(cachedData);
        setState(() {
          _earnings = parsed;
          _isLoading = parsed.isEmpty;
        });
      }

      print('🌐 Fetching fresh earnings today data from API...');
      final response = await _perplexityService.getEarningsToday();
      print('📎 Earnings today API response length: ${response.length}');
      await _dbService.cacheData('earnings_today', response);
      final parsed = ResponseParser.parseEarningsToday(response);

      setState(() {
        _earnings = parsed;
        _isLoading = false;
      });
      print('✅ Successfully loaded ${parsed.length} earnings today items');
    } catch (e) {
      print('❌ Error loading earnings today data: $e');
      setState(() {
        _error = 'Failed to load earnings today data: ${e.toString()}';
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
              Colors.teal.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: _isLoading && _earnings.isEmpty
                    ? _buildLoadingState()
                    : _error != null && _earnings.isEmpty
                        ? _buildErrorState()
                        : _buildEarningsList(),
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
          colors: [Colors.teal.shade900, Colors.teal.shade700],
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
              'Earnings Today',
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
      message: 'Loading earnings...',
      subtitle: 'Fetching today\'s earnings schedule',
    );
  }

  Widget _buildErrorState() {
    return AppErrorWidget(
      errorMessage: _error,
      onRetry: _loadData,
      title: 'Failed to Load Earnings',
      description: 'Unable to fetch today\'s earnings data from the server.',
    );
  }

  Widget _buildEarningsList() {
    if (_earnings.isEmpty) {
      return Center(
        child: Text(
          'No earnings scheduled for today',
          style: GoogleFonts.inter(fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _earnings.length,
        itemBuilder: (context, index) {
          return _buildEarningCard(_earnings[index], index + 1);
        },
      ),
    );
  }

  Widget _buildEarningCard(Earning earning, int number) {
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
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.teal.shade900,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    earning.companyName,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.access_time,
                          size: 16, color: Colors.teal.shade700),
                      const SizedBox(width: 4),
                      Text(
                        earning.time,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.teal.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 16, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

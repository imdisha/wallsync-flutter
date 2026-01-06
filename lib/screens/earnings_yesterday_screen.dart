import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/perplexity_service.dart';
import '../services/database_service.dart';
import '../utils/response_parser.dart';
import '../models/earning_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import 'dart:async';

class EarningsYesterdayScreen extends StatefulWidget {
  const EarningsYesterdayScreen({super.key});

  @override
  State<EarningsYesterdayScreen> createState() =>
      _EarningsYesterdayScreenState();
}

class _EarningsYesterdayScreenState extends State<EarningsYesterdayScreen> {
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
        companyName: 'Loading Yesterday\'s Earnings...',
        time: 'Yesterday',
        revenue: 'Loading...',
        eps: 'Loading...',
        summary: 'Fetching yesterday\'s earnings results and analysis',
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
      print('🔍 Loading earnings yesterday data...');
      final cachedData = await _dbService.getCachedData('earnings_yesterday');
      if (cachedData != null && cachedData.isNotEmpty) {
        print('📊 Found cached data: ${cachedData.length} characters');
        final parsed = ResponseParser.parseEarningsYesterday(cachedData);
        setState(() {
          _earnings = parsed;
          _isLoading = parsed.isEmpty;
        });
      }

      print('🌐 Fetching fresh data from API...');
      final response = await _perplexityService.getEarningsYesterday();
      print('📎 Earnings yesterday API response length: ${response.length}');
      await _dbService.cacheData('earnings_yesterday', response);
      final parsed = ResponseParser.parseEarningsYesterday(response);

      setState(() {
        _earnings = parsed;
        _isLoading = false;
      });
      print('✅ Successfully loaded ${parsed.length} earnings yesterday items');
    } catch (e) {
      print('❌ Error loading earnings yesterday: $e');
      setState(() {
        _error = 'Failed to load earnings data: ${e.toString()}';
        _isLoading = false;
        // If no cached data, show empty state
        if (_earnings.isEmpty) {
          _earnings = [];
        }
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
              Colors.indigo.shade50,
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
          colors: [Colors.indigo.shade900, Colors.indigo.shade700],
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
              'Earnings Yesterday',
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
      subtitle: 'Fetching yesterday\'s earnings results',
    );
  }

  Widget _buildErrorState() {
    return AppErrorWidget(
      errorMessage: _error,
      onRetry: _loadData,
      title: 'Failed to Load Earnings',
      description:
          'Unable to fetch yesterday\'s earnings data from the server.',
    );
  }

  Widget _buildEarningsList() {
    if (_earnings.isEmpty) {
      return Center(
        child: Text(
          'No earnings data available',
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
    Color resultColor = Colors.grey;
    IconData resultIcon = Icons.help_outline;

    if (earning.result != null) {
      final resultLower = earning.result!.toLowerCase();
      if (resultLower.contains('beat') ||
          resultLower.contains('exceed') ||
          resultLower.contains('positive')) {
        resultColor = Colors.green;
        resultIcon = Icons.trending_up;
      } else if (resultLower.contains('miss') ||
          resultLower.contains('below') ||
          resultLower.contains('negative')) {
        resultColor = Colors.red;
        resultIcon = Icons.trending_down;
      }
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
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade900,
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
                      if (earning.result != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(resultIcon, size: 16, color: resultColor),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                earning.result!,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: resultColor,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (earning.revenue != null ||
                earning.earningsPerShare != null) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              if (earning.revenue != null)
                _buildStatRow('Revenue', earning.revenue!, Icons.attach_money),
              if (earning.earningsPerShare != null)
                _buildStatRow(
                    'EPS', earning.earningsPerShare!, Icons.show_chart),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade900,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

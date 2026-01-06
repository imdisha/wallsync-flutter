import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

class PerplexityService {
  static const String apiKey = String.fromEnvironment('PERPLEXITY_API_KEY');

  static const String baseUrl = 'https://api.perplexity.ai/chat/completions';
  static const String model = 'sonar-pro';

  // Category to query mapping
  static const Map<String, String> _categoryQueries = {
    'usa_housing':
        'Top 5 News Updates: US Housing Market as of today. Provide a structured response with title and description for each news item.',
    'financial_events':
        'Top 5 financial events today in USA, Japan, and EU with event title, exact times (in EDT), a two-line description of each event, and an explanation of likely market impacts. Format as structured data.',
    'bond_markets':
        'Top 5 News: USA, Japanese, and Chinese Bond Markets as of today. Provide structured response with title and description for each market.',
    'earnings_today':
        'Top 10 USA companies which have earnings today and what time in EST. Provide company name, exact time in EST, and expected performance.',
    'earnings_yesterday':
        'Top 10 USA companies which had earnings yesterday and how was it. Provide company name, revenue results, earnings per share, and overall performance summary.',
    'japan_economy':
        'Top 5 news updates on the Japanese economy as of today. Provide structured response with title and description for each news item.',
    'chinese_economy':
        'Key developments in the Chinese economy as of today. Provide structured response with title and description for each news item.',
  };

  /// Centralized method to fetch news for any category
  Future<String> fetchNews({required String category}) async {
    final query = _categoryQueries[category];
    if (query == null) {
      throw Exception('Unknown category: $category');
    }

    print('🔍 Fetching data for category: $category');
    print('📝 Query: $query');

    try {
      final response = await fetchData(query);
      print(
          '✅ Successfully fetched ${response.length} characters for $category');
      return response;
    } catch (e) {
      print('❌ Error fetching data for $category: $e');
      rethrow;
    }
  }

  Future<String> fetchData(String prompt, {int retries = 2}) async {
    for (int i = 0; i <= retries; i++) {
      try {
        print(
            'Making API request to: $baseUrl (attempt ${i + 1}/${retries + 1})');
        print('Using model: $model');

        final response = await http
            .post(
              Uri.parse(baseUrl),
              headers: {
                'Authorization': 'Bearer $apiKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'model': model,
                'messages': [
                  {
                    'role': 'user',
                    'content': prompt,
                  }
                ],
              }),
            )
            .timeout(const Duration(seconds: 30));

        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final content = data['choices'][0]['message']['content'] ?? '';
          if (content.isEmpty) {
            throw Exception('Empty response from API');
          }
          print('Parsed content: $content');
          return content;
        } else if (response.statusCode == 429 && i < retries) {
          // Rate limit, wait and retry
          print('Rate limited, waiting before retry...');
          await Future.delayed(Duration(seconds: 2 * (i + 1)));
          continue;
        } else {
          print('Error response: ${response.body}');
          throw Exception(
              'Failed to fetch data: ${response.statusCode} - ${response.body}');
        }
      } on TimeoutException {
        if (i < retries) {
          print('Request timed out, retrying...');
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }
        print('Request timed out');
        throw Exception(
            'Request timed out. Please check your internet connection.');
      } catch (e) {
        if (i < retries && !e.toString().contains('SocketException')) {
          print('Request failed, retrying: $e');
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }
        print('Exception in fetchData: $e');
        if (e.toString().contains('SocketException')) {
          throw Exception('No internet connection. Please check your network.');
        }
        throw Exception('Error fetching data: $e');
      }
    }
    throw Exception('Failed after all retries');
  }

  // Backward compatibility methods - delegate to centralized fetchNews
  Future<String> getUSAHousingMarketNews() async {
    return await fetchNews(category: 'usa_housing');
  }

  Future<String> getFinancialEvents() async {
    return await fetchNews(category: 'financial_events');
  }

  Future<String> getJapanEconomyNews() async {
    return await fetchNews(category: 'japan_economy');
  }

  Future<String> getChineseEconomyNews() async {
    return await fetchNews(category: 'chinese_economy');
  }

  Future<String> getBondMarketsNews() async {
    return await fetchNews(category: 'bond_markets');
  }

  Future<String> getEarningsToday() async {
    return await fetchNews(category: 'earnings_today');
  }

  Future<String> getEarningsYesterday() async {
    return await fetchNews(category: 'earnings_yesterday');
  }
}

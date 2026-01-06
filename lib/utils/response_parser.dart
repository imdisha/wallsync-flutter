import '../models/news_model.dart';
import '../models/financial_event_model.dart';
import '../models/earning_model.dart';

class ResponseParser {
  // Clean markdown and special characters from text
  static String cleanText(String text) {
    if (text.isEmpty) return text;

    return text
        .replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'$1') // Remove bold
        .replaceAll(RegExp(r'\*(.*?)\*'), r'$1') // Remove italic
        .replaceAll(RegExp(r'#{1,6}\s*'), '') // Remove headers
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^)]+\)'), r'$1') // Remove links
        .replaceAll(RegExp(r'[^\w\s.,!?()-:$%]'), '') // Keep basic punctuation
        .trim();
  }

  static List<NewsItem> parseHousingMarketNews(String response) {
    final items = <NewsItem>[];
    if (response.trim().isEmpty) return items;
    
    final lines = response.split('\n');

    String? currentTitle;
    String? currentDescription;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith(RegExp(r'^\d+\.|^-|^\u2022'))) {
        if (currentTitle != null && currentDescription != null && currentTitle.isNotEmpty) {
          items.add(NewsItem(
            title: currentTitle,
            description: currentDescription,
          ));
        }
        currentTitle =
            cleanText(line.replaceFirst(RegExp(r'^\d+\.|^-|^\u2022'), '').trim());
        currentDescription = '';
      } else if (currentTitle != null) {
        final existingDesc = currentDescription ?? '';
        currentDescription =
            existingDesc + (existingDesc.isEmpty ? '' : ' ') + cleanText(line);
      }
    }

    if (currentTitle != null && currentDescription != null && currentTitle.isNotEmpty) {
      items.add(NewsItem(
        title: cleanText(currentTitle),
        description: cleanText(currentDescription),
      ));
    }

    // If no structured items found, try to create some from the raw content
    if (items.isEmpty && response.trim().isNotEmpty) {
      final sentences = response.split(RegExp(r'\.|\\n'));
      var title = sentences.isNotEmpty ? sentences[0].trim() : 'Market Update';
      var description = sentences.length > 1 ? sentences.skip(1).take(3).join('. ').trim() : response.trim();
      
      if (title.isNotEmpty) {
        items.add(NewsItem(
          title: cleanText(title),
          description: cleanText(description),
        ));
      }
    }

    return items.take(5).toList();
  }

  static List<FinancialEvent> parseFinancialEvents(String response) {
    final events = <FinancialEvent>[];
    final lines = response.split('\n');

    String? currentTitle;
    String? currentDescription;
    String? currentTime;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith(RegExp(r'^\d+\.|^-|^\u2022'))) {
        if (currentTitle != null && currentDescription != null) {
          events.add(FinancialEvent(
            title: currentTitle,
            description: currentDescription,
            time: currentTime ?? 'Today',
            marketImpact: 'Medium',
            region: 'US',
          ));
        }
        currentTitle =
            cleanText(line.replaceFirst(RegExp(r'^\d+\.|^-|^\u2022'), '').trim());
        currentDescription = '';
        currentTime = 'Today';
      } else if (currentTitle != null) {
        final lowerLine = line.toLowerCase();
        if (lowerLine.contains('date') ||
            lowerLine.contains('time') ||
            lowerLine.contains('scheduled')) {
          currentTime = cleanText(line);
        } else {
          final existingDesc = currentDescription ?? '';
          currentDescription =
              existingDesc + (existingDesc.isEmpty ? '' : ' ') + cleanText(line);
        }
      }
    }

    if (currentTitle != null && currentDescription != null) {
      events.add(FinancialEvent(
        title: cleanText(currentTitle),
        description: cleanText(currentDescription),
        time: cleanText(currentTime ?? 'Today'),
        marketImpact: 'Medium',
        region: 'US',
      ));
    }

    return events.take(10).toList();
  }

  static List<NewsItem> parseJapanEconomyNews(String response) {
    final items = <NewsItem>[];
    final lines = response.split('\n');

    String? currentTitle;
    String? currentDescription;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith(RegExp(r'^\d+\.|^-|^\u2022'))) {
        if (currentTitle != null && currentDescription != null) {
          items.add(NewsItem(
            title: currentTitle,
            description: currentDescription,
          ));
        }
        currentTitle =
            cleanText(line.replaceFirst(RegExp(r'^\d+\.|^-|^\u2022'), '').trim());
        currentDescription = '';
      } else if (currentTitle != null) {
        final existingDesc = currentDescription ?? '';
        currentDescription =
            existingDesc + (existingDesc.isEmpty ? '' : ' ') + cleanText(line);
      }
    }

    if (currentTitle != null && currentDescription != null) {
      items.add(NewsItem(
        title: cleanText(currentTitle),
        description: cleanText(currentDescription),
      ));
    }

    return items.take(10).toList();
  }

  static List<NewsItem> parseChineseEconomyNews(String response) {
    final items = <NewsItem>[];
    final lines = response.split('\n');

    String? currentTitle;
    String? currentDescription;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith(RegExp(r'^\d+\.|^-|^\u2022'))) {
        if (currentTitle != null && currentDescription != null) {
          items.add(NewsItem(
            title: currentTitle,
            description: currentDescription,
          ));
        }
        currentTitle =
            cleanText(line.replaceFirst(RegExp(r'^\d+\.|^-|^\u2022'), '').trim());
        currentDescription = '';
      } else if (currentTitle != null) {
        final existingDesc = currentDescription ?? '';
        currentDescription =
            existingDesc + (existingDesc.isEmpty ? '' : ' ') + cleanText(line);
      }
    }

    if (currentTitle != null && currentDescription != null) {
      items.add(NewsItem(
        title: cleanText(currentTitle),
        description: cleanText(currentDescription),
      ));
    }

    return items.take(10).toList();
  }

  static List<NewsItem> parseBondMarketsNews(String response) {
    final items = <NewsItem>[];
    final lines = response.split('\n');

    String? currentTitle;
    String? currentDescription;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith(RegExp(r'^\d+\.|^-|^\u2022'))) {
        if (currentTitle != null && currentDescription != null) {
          items.add(NewsItem(
            title: currentTitle,
            description: currentDescription,
          ));
        }
        currentTitle =
            cleanText(line.replaceFirst(RegExp(r'^\d+\.|^-|^\u2022'), '').trim());
        currentDescription = '';
      } else if (currentTitle != null) {
        final existingDesc = currentDescription ?? '';
        currentDescription =
            existingDesc + (existingDesc.isEmpty ? '' : ' ') + cleanText(line);
      }
    }

    if (currentTitle != null && currentDescription != null) {
      items.add(NewsItem(
        title: cleanText(currentTitle),
        description: cleanText(currentDescription),
      ));
    }

    return items.take(10).toList();
  }

  static List<Earning> parseEarningsToday(String response) {
    final earnings = <Earning>[];
    final lines = response.split('\n');

    String? currentCompany;
    String? currentResult;
    String? currentRevenue;
    String? currentEPS;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith(RegExp(r'^\d+\.|^-|^•'))) {
        if (currentCompany != null) {
          earnings.add(Earning(
            companyName: currentCompany,
            time: 'Today',
            result: currentResult,
            revenue: currentRevenue,
            earningsPerShare: currentEPS,
          ));
        }
        currentCompany = line.replaceFirst(RegExp(r'^\d+\.|^-|^•'), '').trim();
        currentResult = '';
        currentRevenue = '';
        currentEPS = '';
      } else if (currentCompany != null) {
        final lowerLine = line.toLowerCase();
        if (lowerLine.contains('revenue')) {
          currentRevenue = line;
        } else if (lowerLine.contains('eps') ||
            lowerLine.contains('earnings per share')) {
          currentEPS = line;
        } else {
          final existingResult = currentResult ?? '';
          currentResult =
              existingResult + (existingResult.isEmpty ? '' : ' ') + line;
        }
      }
    }

    if (currentCompany != null) {
      earnings.add(Earning(
        companyName: currentCompany,
        time: 'Today',
        result: currentResult,
        revenue: currentRevenue,
        earningsPerShare: currentEPS,
      ));
    }

    return earnings.take(10).toList();
  }

  static List<Earning> parseEarningsYesterday(String response) {
    final earnings = <Earning>[];
    final lines = response.split('\n');

    String? currentCompany;
    String? currentRevenue;
    String? currentEps;
    String? currentSummary;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith(RegExp(r'^\d+\.|^-|^•'))) {
        // Save previous earning if exists
        if (currentCompany != null) {
          earnings.add(Earning(
            companyName: cleanText(currentCompany),
            time: 'Yesterday',
            revenue: cleanText(currentRevenue ?? 'N/A'),
            eps: cleanText(currentEps ?? 'N/A'),
            summary: cleanText(currentSummary ?? ''),
          ));
        }
        
        // Start new earning
        currentCompany = line.replaceFirst(RegExp(r'^\d+\.|^-|^•'), '').trim();
        currentRevenue = null;
        currentEps = null;
        currentSummary = null;
      } else if (currentCompany != null) {
        final lowerLine = line.toLowerCase();
        if (lowerLine.contains('revenue') || lowerLine.contains('sales')) {
          currentRevenue = line;
        } else if (lowerLine.contains('eps') || lowerLine.contains('earnings per share')) {
          currentEps = line;
        } else {
          final existingSummary = currentSummary ?? '';
          currentSummary = existingSummary + (existingSummary.isEmpty ? '' : ' ') + line;
        }
      }
    }

    // Add last earning
    if (currentCompany != null) {
      earnings.add(Earning(
        companyName: cleanText(currentCompany),
        time: 'Yesterday',
        revenue: cleanText(currentRevenue ?? 'N/A'),
        eps: cleanText(currentEps ?? 'N/A'),
        summary: cleanText(currentSummary ?? ''),
      ));
    }

    return earnings.take(10).toList();
  }

  static List<NewsItem> parseEconomyNews(String response) {
    final items = <NewsItem>[];
    final lines = response.split('\n');

    String? currentTitle;
    String? currentDescription;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith(RegExp(r'^\d+\.|^-|^\u2022'))) {
        if (currentTitle != null && currentDescription != null) {
          items.add(NewsItem(
            title: currentTitle,
            description: currentDescription,
          ));
        }
        currentTitle =
            cleanText(line.replaceFirst(RegExp(r'^\d+\.|^-|^\u2022'), '').trim());
        currentDescription = '';
      } else if (currentTitle != null) {
        final existingDesc = currentDescription ?? '';
        currentDescription =
            existingDesc + (existingDesc.isEmpty ? '' : ' ') + cleanText(line);
      }
    }

    if (currentTitle != null && currentDescription != null) {
      items.add(NewsItem(
        title: cleanText(currentTitle),
        description: cleanText(currentDescription),
      ));
    }

    return items.take(10).toList();
  }
}

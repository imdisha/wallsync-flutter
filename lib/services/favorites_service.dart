import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/news_model.dart';
import '../models/financial_event_model.dart';
import '../models/earning_model.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorites_news';
  static const String _favoritesEventsKey = 'favorites_events';
  static const String _favoritesEarningsKey = 'favorites_earnings';

  // News Items
  static Future<List<NewsItem>> getFavoriteNews() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];
    return favoritesJson
        .map((json) => NewsItem.fromJson(jsonDecode(json)))
        .toList();
  }

  static Future<bool> isNewsFavorite(NewsItem item) async {
    final favorites = await getFavoriteNews();
    return favorites.any((fav) => fav.title == item.title && fav.description == item.description);
  }

  static Future<void> addFavoriteNews(NewsItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteNews();
    
    // Check if already favorite
    if (!favorites.any((fav) => fav.title == item.title && fav.description == item.description)) {
      favorites.add(item);
      final favoritesJson = favorites.map((item) => jsonEncode(item.toJson())).toList();
      await prefs.setStringList(_favoritesKey, favoritesJson);
    }
  }

  static Future<void> removeFavoriteNews(NewsItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteNews();
    favorites.removeWhere((fav) => fav.title == item.title && fav.description == item.description);
    final favoritesJson = favorites.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_favoritesKey, favoritesJson);
  }

  // Financial Events
  static Future<List<FinancialEvent>> getFavoriteEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getStringList(_favoritesEventsKey) ?? [];
    return favoritesJson
        .map((json) => FinancialEvent.fromJson(jsonDecode(json)))
        .toList();
  }

  static Future<bool> isEventFavorite(FinancialEvent event) async {
    final favorites = await getFavoriteEvents();
    return favorites.any((fav) => fav.title == event.title && fav.time == event.time);
  }

  static Future<void> addFavoriteEvent(FinancialEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteEvents();
    
    if (!favorites.any((fav) => fav.title == event.title && fav.time == event.time)) {
      favorites.add(event);
      final favoritesJson = favorites.map((item) => jsonEncode(item.toJson())).toList();
      await prefs.setStringList(_favoritesEventsKey, favoritesJson);
    }
  }

  static Future<void> removeFavoriteEvent(FinancialEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteEvents();
    favorites.removeWhere((fav) => fav.title == event.title && fav.time == event.time);
    final favoritesJson = favorites.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_favoritesEventsKey, favoritesJson);
  }

  // Earnings
  static Future<List<Earning>> getFavoriteEarnings() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getStringList(_favoritesEarningsKey) ?? [];
    return favoritesJson
        .map((json) => Earning.fromJson(jsonDecode(json)))
        .toList();
  }

  static Future<bool> isEarningFavorite(Earning earning) async {
    final favorites = await getFavoriteEarnings();
    return favorites.any((fav) => fav.companyName == earning.companyName && fav.time == earning.time);
  }

  static Future<void> addFavoriteEarning(Earning earning) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteEarnings();
    
    if (!favorites.any((fav) => fav.companyName == earning.companyName && fav.time == earning.time)) {
      favorites.add(earning);
      final favoritesJson = favorites.map((item) => jsonEncode(item.toJson())).toList();
      await prefs.setStringList(_favoritesEarningsKey, favoritesJson);
    }
  }

  static Future<void> removeFavoriteEarning(Earning earning) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteEarnings();
    favorites.removeWhere((fav) => fav.companyName == earning.companyName && fav.time == earning.time);
    final favoritesJson = favorites.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_favoritesEarningsKey, favoritesJson);
  }
}


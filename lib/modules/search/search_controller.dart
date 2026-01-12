import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/models/autocomplete_suggestion.dart';
import 'package:aavak_egs/services/api/product_api_service.dart';

class SearchScreenController extends GetxController {
  final TextEditingController searchTextController = TextEditingController();

  final RxList<String> recentSearches = <String>[
    "Wired Earphone",
    "Raincoat",
    "Wipes",
    "Handwash",
    "Biscuit",
    "Bajali wafer",
    "Bottle",
  ].obs;

  final RxList<Product> recentlyViewed = <Product>[].obs;

  final RxList<Product> trending = <Product>[].obs;

  // Search state
  final RxList<AutocompleteSuggestion> autocompleteSuggestions =
      <AutocompleteSuggestion>[].obs;
  final RxBool isSearching = false.obs;
  final RxString currentQuery = ''.obs;
  final Rx<ApiRes<ProductListResponse>> searchResultsRes = Rx(ApiRes.none());
  final RxList<Product> searchProducts = <Product>[].obs;
  final RxBool showSearchResults = false.obs;

  Timer? _debounceTimer;
  Timer? _autocompleteTimer;

  @override
  void onInit() {
    super.onInit();
    searchTextController.addListener(_onSearchTextChanged);
  }

  void _onSearchTextChanged() {
    final query = searchTextController.text.trim();

    if (query.isEmpty) {
      showSearchResults.value = false;
      autocompleteSuggestions.clear();
      _autocompleteTimer?.cancel();
      return;
    }

    currentQuery.value = query;

    // Debounce autocomplete
    _autocompleteTimer?.cancel();
    _autocompleteTimer = Timer(const Duration(milliseconds: 300), () {
      fetchAutocomplete(query);
    });
  }

  Future<void> fetchAutocomplete(String query) async {
    if (query.trim().isEmpty) {
      autocompleteSuggestions.clear();
      return;
    }

    try {
      final response = await ProductApiService.instance.fetchAutocomplete(
        query: query,
      );
      if (response.status == ApiStatus.success) {
        autocompleteSuggestions.assignAll(response.data.suggestions);
      } else {
        autocompleteSuggestions.clear();
      }
    } catch (e) {
      debugPrint('Error fetching autocomplete: $e');
      autocompleteSuggestions.clear();
    }
  }

  Future<void> performSearch(String query) async {
    if (query.trim().isEmpty) {
      showSearchResults.value = false;
      searchResultsRes.value = ApiRes.none();
      return;
    }

    showSearchResults.value = true;
    isSearching.value = true;
    searchResultsRes.value = ApiRes.loading();
    addRecentSearch(query);

    try {
      final response = await ProductApiService.instance.fetchProductsList(
        page: 1,
        pageSize: 20,
        search: query,
        sortByField: 'createdAt',
        isAscending: false,
      );

      searchResultsRes.value = response;

      if (response.status == ApiStatus.success) {
        searchProducts.assignAll(response.data.data);
      } else {
        searchProducts.clear();
      }
    } catch (e) {
      debugPrint('Error performing search: $e');
      searchResultsRes.value = ApiRes.copy(
        status: ApiStatus.error,
        message: 'Failed to search products',
        error: ApiError.unknown(title: 'Search Error', message: e.toString()),
      );
      searchProducts.clear();
    } finally {
      isSearching.value = false;
    }
  }

  void onSuggestionTap(AutocompleteSuggestion suggestion) {
    searchTextController.text = suggestion.keyword;
    performSearch(suggestion.keyword);
  }

  void onSearchSubmitted(String query) {
    performSearch(query);
  }

  void clearRecentSearches() => recentSearches.clear();

  void addRecentSearch(String q) {
    if (q.trim().isEmpty) return;
    recentSearches.remove(q);
    recentSearches.insert(0, q);
    // keep a reasonable limit
    if (recentSearches.length > 12) recentSearches.removeLast();
  }

  void clearSearch() {
    searchTextController.clear();
    showSearchResults.value = false;
    searchResultsRes.value = ApiRes.none();
    searchProducts.clear();
    autocompleteSuggestions.clear();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    _autocompleteTimer?.cancel();
    searchTextController.removeListener(_onSearchTextChanged);
    searchTextController.dispose();
    super.onClose();
  }
}

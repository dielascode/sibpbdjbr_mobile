import 'package:get/get.dart';
import '../models/public_models.dart';
import '../services/public_service.dart';

class PublicController extends GetxController {
  final PublicService _service;

  PublicController(this._service);

  // --- HOME STATE ---
  final Rxn<PublicHomeData> homeData = Rxn<PublicHomeData>();
  final RxBool isHomeLoading = false.obs;
  final RxString homeError = ''.obs;

  // --- NEWS STATE ---
  final RxList<PublicCategory> categories = <PublicCategory>[].obs;
  final RxList<PublicNews> newsList = <PublicNews>[].obs;
  final Rx<PublicNewsPagination> pagination = PublicNewsPagination.empty().obs;
  final RxnInt selectedCategoryId = RxnInt();
  final RxString searchQuery = ''.obs;
  final RxBool isNewsLoading = false.obs;
  final RxBool isNewsLoadingMore = false.obs;
  final RxString newsError = ''.obs;

  // --- NEWS DETAIL STATE ---
  final Rxn<PublicNews> selectedNewsDetail = Rxn<PublicNews>();
  final RxBool isDetailLoading = false.obs;
  final RxString detailError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchHome();
    fetchNews();
  }

  // --- HOME ACTIONS ---
  Future<void> fetchHome() async {
    isHomeLoading.value = true;
    homeError.value = '';
    try {
      final result = await _service.getHome();
      homeData.value = result;
    } catch (e) {
      homeError.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isHomeLoading.value = false;
    }
  }

  Future<void> refreshHome() async {
    await Future.wait([
      fetchHome(),
      fetchNews(resetPage: true),
    ]);
  }

  // --- NEWS ACTIONS ---
  Future<void> fetchNews({bool resetPage = true}) async {
    if (resetPage) {
      isNewsLoading.value = true;
      newsError.value = '';
    } else {
      isNewsLoadingMore.value = true;
    }

    try {
      final page = resetPage ? 1 : pagination.value.currentPage + 1;
      final result = await _service.getNews(
        categoryId: selectedCategoryId.value,
        search: searchQuery.value,
        page: page,
      );

      if (resetPage) {
        categories.assignAll(result.categories);
        newsList.assignAll(result.news);
      } else {
        newsList.addAll(result.news);
      }
      pagination.value = result.pagination;
    } catch (e) {
      newsError.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isNewsLoading.value = false;
      isNewsLoadingMore.value = false;
    }
  }

  void filterByCategory(int? categoryId) {
    if (selectedCategoryId.value == categoryId) return;
    selectedCategoryId.value = categoryId;
    fetchNews(resetPage: true);
  }

  void searchNews(String query) {
    searchQuery.value = query;
    fetchNews(resetPage: true);
  }

  Future<void> loadMoreNews() async {
    if (isNewsLoading.value || isNewsLoadingMore.value) return;
    if (pagination.value.currentPage < pagination.value.lastPage) {
      await fetchNews(resetPage: false);
    }
  }

  // --- NEWS DETAIL ACTION ---
  Future<void> fetchNewsDetail(int id) async {
    isDetailLoading.value = true;
    detailError.value = '';
    try {
      final detail = await _service.getNewsDetail(id);
      selectedNewsDetail.value = detail;
    } catch (e) {
      detailError.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isDetailLoading.value = false;
    }
  }
}

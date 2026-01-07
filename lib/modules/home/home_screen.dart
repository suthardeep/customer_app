import 'dart:io';

import 'package:aavak_egs/const/asset_const.dart';
import 'package:aavak_egs/custom/category_card.dart';
import 'package:aavak_egs/custom/coin_balance_badge.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/custom/custom_text_field.dart';
import 'package:aavak_egs/custom/product_card.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/utils/extension.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/catalog_service.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: Platform.isAndroid,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildSearchBar(),
              const SizedBox(height: 16),
              _buildHeroBanner(),
              const SizedBox(height: 24),
              _buildSectionTitle('Explore Categories'),
              const SizedBox(height: 12),
              _buildCategoriesGrid(),
              const SizedBox(height: 24),
              _buildFlashSaleSection(),
              const SizedBox(height: 24),
              _buildHeaderWithAction('Featured Campaigns'),
              const SizedBox(height: 12),
              _buildFeaturedCampaignsList(),
              const SizedBox(height: 24),
              _buildSectionTitle(
                'Trending Products',
                icon: Icons.whatshot,
                iconColor: AppColors.orange,
              ),
              const SizedBox(height: 12),
              _buildTrendingProductsGrid(),
              const SizedBox(height: 24),
              _buildFeaturedProductSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Make the location header tappable to open the location bottom sheet
          InkWell(
            onTap: controller.openLocationBottomSheet,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Text(
                      'Home',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    Icon(Icons.keyboard_arrow_down, size: 20),
                  ],
                ),
                const SizedBox(height: 2),
                Obx(() {
                  if (controller.addresses.isEmpty) {
                    return const Text(
                      'Location not set',
                      style: TextStyle(color: AppColors.grey, fontSize: 12),
                    );
                  }
                  final a = controller.addresses[controller.selectedAddressIndex.value];
                  final short = '${a.displayLine.split(',').first}, ${a.city}';
                  return Text(
                    short,
                    style: const TextStyle(color: AppColors.grey, fontSize: 12),
                  );
                }),
              ],
            ),
          ),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white,
                  border: Border.all(color: AppColors.lightBorder),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  icon: SvgPicture.asset(
                    AssetConst.notificationIcon,
                    width: 20,
                    height: 20,
                    colorFilter: const ColorFilter.mode(AppColors.black, BlendMode.srcIn),
                  ),
                  onPressed: () {},
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                ),
              ),
              const SizedBox(width: 8),
              CoinBalanceBadge(label: '120', coinSize: 40, showGoldenBottom: true),
              IconButton(
                icon: const Icon(Icons.logout, color: AppColors.black),
                onPressed: controller.logout,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () {
        Get.toNamed(RouterUtils.searchScreen);
      },
      child: CustomTextField(
        label: null,
        isEnabled: false,
        textEditingController: TextEditingController(),
        hintText: 'Search for "Casual Shirts"',
        prefixIcon: Icons.search,
        textColor: AppColors.black,
        suffixIcon: Icon(Icons.mic_none),
        borderColor: AppColors.grey,
      ).paddingSymmetric(horizontal: 16.0),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.black,
        image: const DecorationImage(
          image: NetworkImage('https://picsum.photos/800/400?image=9'),
          fit: BoxFit.cover,
          opacity: 0.8,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Mega Sale -',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const Text(
              '50% OFF',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
              ),
              child: const Text('Shop Now'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {IconData? icon, Color? iconColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 8),
          ],
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildHeaderWithAction(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid() {
    return SizedBox(
      height: 270,
      child: GridView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        // Use catalog categories to keep indices in sync with CategoryDetail
        itemCount: CatalogService.instance.getCategories().length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.2,
        ),
        itemBuilder: (context, index) {
          final category = CatalogService.instance.getCategories()[index];

          return CategoryCard(
            title: category.name,
            imageUrl: category.imageUrl,
            onTap: () {
              Get.toNamed(RouterUtils.categoryDetail, arguments: {'index': index});
            },
          );
        },
      ),
    );
  }

  Widget _buildFlashSaleSection() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildPosterCard(
            const Color(0xFFFFCDD2),
            "FLASH\nSALE",
            "https://picsum.photos/150/200?image=10",
          ),
          const SizedBox(width: 12),
          _buildPosterCard(
            AppColors.lightBackground,
            "WINTER\nCOLLECTION",
            "https://picsum.photos/150/200?image=11",
          ),
        ],
      ),
    );
  }

  Widget _buildPosterCard(Color color, String text, String imgUrl) {
    return Container(
      width: 160,
      height: 200,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(
          image: NetworkImage(imgUrl),
          fit: BoxFit.cover,
          opacity: 0.9,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
          shadows: [Shadow(blurRadius: 2, color: AppColors.lightShadow)],
        ),
      ),
    );
  }

  Widget _buildFeaturedCampaignsList() {
    return SizedBox(
      height: 140,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          return Container(
            width: 260,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.deepOrange,
              image: const DecorationImage(
                image: NetworkImage("https://picsum.photos/260/140?image=12"),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrendingProductsGrid() {
    final trending = CatalogService.instance.getTrendingProducts();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.58,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: trending.length,
      itemBuilder: (context, index) {
        return ProductCard(product: trending[index], showDiscountInLine: false);
      },
    );
  }

  Widget _buildFeaturedProductSection() {
    return Container(
      color: AppColors.featuredBackground,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Featured Product',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 310,
            child: Builder(
              builder: (context) {
                final featured = CatalogService.instance.getFeaturedProducts();
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: featured.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (_, index) {
                    return SizedBox(
                      width: 160,
                      child: ProductCard(
                        product: featured[index],
                        showDiscountInLine: true,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          70.g,
        ],
      ),
    );
  }
}

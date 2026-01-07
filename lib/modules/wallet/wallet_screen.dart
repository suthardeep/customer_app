import 'package:aavak_egs/custom/aavak_coin.dart';
import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/models/transaction_model.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/utils/extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/wallet/wallet_controller.dart';

class WalletScreen extends GetView<WalletController> {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SimpleAppBar(
        title: 'Aavak Balance',
        showBack: true,
        showBottomDivider: true,
      ),
      body: Obx(
        () => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: controller.refreshWalletData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBalanceHeader(),
                      Divider(height: 1, color: AppColors.borderEE),
                      16.g,
                      _buildEarnMembershipBanner(),
                      16.g,
                      _buildTransactionHistory(),
                      120.g,
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  /// Balance header section with coin and withdraw button
  Widget _buildBalanceHeader() {
    return Container(
      color: AppColors.lightSurface,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          // Coin icon with balance
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AavakCoin(size: 32),
              const SizedBox(width: 8),
              Obx(
                () => Text(
                  controller.balance.value.toString(),
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lightText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Available Balance',
            style: TextStyle(fontSize: 14, color: AppColors.lightTextSecondary),
          ),
          const SizedBox(height: 24),

          // Redeem amount and withdraw button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Redeem amount',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () {},
                        child: const Icon(
                          Icons.info_outline,
                          size: 14,
                          color: AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      AavakCoin(size: 16),
                      const SizedBox(width: 6),
                      Obx(
                        () => Text(
                          controller.redeemAmount.value.toString(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lightText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 20),
              CustomRaisedButton(
                onTap: controller.handleWithdraw,
                text: 'Withdraw',
                textColor: AppColors.seeAllBlue,
                bgBorderColor: AppColors.seeAllBlue,
                isFilled: false,
                width: 100,
                height: 25,
                padding: 8,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Membership banner
  Widget _buildEarnMembershipBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFFFFF4EE),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFC29C)),
      ),
      child: Row(
        children: [
          const Icon(Icons.percent, size: 16, color: Color(0xFFFF6B9D)),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Earn 5% AavakCoins as a Member',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.lightText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Transaction history section
  Widget _buildTransactionHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Transaction History',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightText,
                ),
              ),
              GestureDetector(
                onTap: controller.viewAllTransactions,
                child: const Text(
                  'See all',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.grayAA,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        8.g,
        Obx(
          () => controller.transactions.isEmpty
              ? Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'No transactions yet',
                      style: TextStyle(color: AppColors.lightTextSecondary, fontSize: 14),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.transactions.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, thickness: 1, color: AppColors.borderEE),
                  itemBuilder: (context, index) {
                    final transaction = controller.transactions[index];
                    return _buildTransactionCard(transaction);
                  },
                ),
        ),
      ],
    );
  }

  /// Individual transaction card
  Widget _buildTransactionCard(WalletTransaction transaction) {
    final isCredit = transaction.isCredit;
    final amountColor = isCredit ? AppColors.success : AppColors.error;
    final amountPrefix = isCredit ? '+' : '-';

    return Container(
      color: AppColors.lightSurface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (transaction.orderId.isNotEmpty) ...[
                  Text(
                    'Order ID: ${transaction.orderId} -',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightText,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  transaction.description,
                  style: TextStyle(
                    fontSize: transaction.orderId.isEmpty ? 13 : 12,
                    fontWeight: transaction.orderId.isEmpty
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: transaction.orderId.isEmpty
                        ? AppColors.lightText
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Transaction on ${transaction.transactionDate.formatTransactionDate}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '$amountPrefix${transaction.amount}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: amountColor,
            ),
          ),
        ],
      ),
    );
  }
}

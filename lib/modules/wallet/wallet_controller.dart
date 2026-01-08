import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/models/transaction_model.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';

class WalletController extends GetxController {
  // Observable variables
  final balance = 1200.obs;
  final redeemAmount = 800.obs;
  final transactions = <WalletTransaction>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchWalletData();
  }

  /// Fetch wallet balance and transaction history
  Future<void> fetchWalletData() async {
    try {
      isLoading.value = true;

      // TODO: Replace with actual API call
      // Simulating API delay
      await Future.delayed(const Duration(milliseconds: 500));

      // Mock data - Replace with actual API response
      balance.value = 1200;
      redeemAmount.value = 800;

      transactions.value = [
        WalletTransaction(
          id: '1',
          orderId: 'OD42598142',
          description: 'Nike Shoes',
          amount: 598,
          type: TransactionType.credit,
          transactionDate: DateTime(2025, 10, 21),
        ),
        WalletTransaction(
          id: '2',
          orderId: '',
          description: 'Daily Check-in Bonus',
          amount: 85,
          type: TransactionType.credit,
          transactionDate: DateTime(2025, 10, 20),
        ),
        WalletTransaction(
          id: '3',
          orderId: 'OD42547820',
          description: 'Boat Earbuds',
          amount: 95,
          type: TransactionType.credit,
          transactionDate: DateTime(2025, 10, 15),
        ),
        WalletTransaction(
          id: '4',
          orderId: '',
          description: 'Redeemed on Hotstar Subscription',
          amount: 110,
          type: TransactionType.debit,
          transactionDate: DateTime(2025, 10, 28),
        ),
        WalletTransaction(
          id: '5',
          orderId: '',
          description: 'Redeemed for ₹50 Flipkart',
          amount: 50,
          type: TransactionType.debit,
          transactionDate: DateTime(2025, 10, 28),
        ),
      ];
    } catch (e) {
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to load wallet data: $e',
        color: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Handle withdraw action
  void handleWithdraw() {
    if (redeemAmount.value <= 0) {
      SnackBarUtils.showSimple(
        title: 'Invalid Amount',
        message: 'Redeem amount must be greater than 0',
        color: Colors.orange,
      );
      return;
    }

    if (redeemAmount.value > balance.value) {
      SnackBarUtils.showSimple(
        title: 'Insufficient Balance',
        message: 'Your redeem amount exceeds available balance',
        color: Colors.orange,
      );
      return;
    }

    // TODO: Implement actual withdraw logic
    SnackBarUtils.showSimple(
      title: 'Withdraw',
      message: 'Withdraw functionality will be implemented',
      color: Colors.blue,
    );
  }

  /// Handle see all transactions
  void viewAllTransactions() {
    // TODO: Navigate to full transaction history or expand the list
    SnackBarUtils.showSimple(
      title: 'Transactions',
      message: 'View all transactions',
      color: Colors.blue,
    );
  }

  /// Refresh wallet data
  Future<void> refreshWalletData() async {
    await fetchWalletData();
  }
}

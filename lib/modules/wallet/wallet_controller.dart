import 'package:get/get.dart';
import 'package:aavak_egs/models/transaction_model.dart';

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
      Get.snackbar(
        'Error',
        'Failed to load wallet data: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Handle withdraw action
  void handleWithdraw() {
    if (redeemAmount.value <= 0) {
      Get.snackbar(
        'Invalid Amount',
        'Redeem amount must be greater than 0',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (redeemAmount.value > balance.value) {
      Get.snackbar(
        'Insufficient Balance',
        'Your redeem amount exceeds available balance',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // TODO: Implement actual withdraw logic
    Get.snackbar(
      'Withdraw',
      'Withdraw functionality will be implemented',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Handle see all transactions
  void viewAllTransactions() {
    // TODO: Navigate to full transaction history or expand the list
    Get.snackbar(
      'Transactions',
      'View all transactions',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Refresh wallet data
  Future<void> refreshWalletData() async {
    await fetchWalletData();
  }
}

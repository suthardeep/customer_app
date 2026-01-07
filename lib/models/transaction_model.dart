class WalletTransaction {
  final String id;
  final String orderId;
  final String description;
  final int amount;
  final TransactionType type;
  final DateTime transactionDate;

  const WalletTransaction({
    required this.id,
    required this.orderId,
    required this.description,
    required this.amount,
    required this.type,
    required this.transactionDate,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] ?? '',
      orderId: json['orderId'] ?? '',
      description: json['description'] ?? '',
      amount: json['amount'] ?? 0,
      type: _parseTransactionType(json['type']),
      transactionDate: json['transactionDate'] != null
          ? DateTime.parse(json['transactionDate'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'description': description,
      'amount': amount,
      'type': type.name,
      'transactionDate': transactionDate.toIso8601String(),
    };
  }

  static TransactionType _parseTransactionType(dynamic type) {
    if (type == null) return TransactionType.credit;
    if (type is TransactionType) return type;

    final typeStr = type.toString().toLowerCase();
    if (typeStr.contains('debit') || typeStr.contains('redeem')) {
      return TransactionType.debit;
    }
    return TransactionType.credit;
  }

  bool get isCredit => type == TransactionType.credit;
  bool get isDebit => type == TransactionType.debit;
}

enum TransactionType {
  credit,
  debit,
}

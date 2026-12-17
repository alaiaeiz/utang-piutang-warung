class Debt {
  final String id;
  final String customerId;
  final int amount;
  final String description;
  final DateTime transactionDate;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const Debt({
    required this.id,
    required this.customerId,
    required this.amount,
    this.description = '',
    required this.transactionDate,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'customer_id': customerId,
        'amount': amount,
        'description': description,
        'transaction_date': transactionDate.toIso8601String(),
        'due_date': dueDate.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_synced': isSynced ? 1 : 0,
      };

  factory Debt.fromMap(Map<String, dynamic> m) => Debt(
        id: m['id'] as String,
        customerId: m['customer_id'] as String,
        amount: m['amount'] as int,
        description: m['description'] as String? ?? '',
        transactionDate: DateTime.parse(m['transaction_date'] as String),
        dueDate: DateTime.parse(m['due_date'] as String),
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
        isSynced: m['is_synced'] == 1,
      );
}

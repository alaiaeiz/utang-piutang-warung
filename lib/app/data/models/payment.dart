class Payment {
  final String id;
  final String debtId;
  final int amount;
  final DateTime paymentDate;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const Payment({
    required this.id,
    required this.debtId,
    required this.amount,
    required this.paymentDate,
    this.note = '',
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'debt_id': debtId,
        'amount': amount,
        'payment_date': paymentDate.toIso8601String(),
        'note': note,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_synced': isSynced ? 1 : 0,
      };

  factory Payment.fromMap(Map<String, dynamic> m) => Payment(
        id: m['id'] as String,
        debtId: m['debt_id'] as String,
        amount: m['amount'] as int,
        paymentDate: DateTime.parse(m['payment_date'] as String),
        note: m['note'] as String? ?? '',
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
        isSynced: m['is_synced'] == 1,
      );
}

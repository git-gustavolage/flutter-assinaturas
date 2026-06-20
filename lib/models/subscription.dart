class Subscription {
  final int? id;
  final int userId;

  final String name;
  final double price;
  final String paymentMethod;

  final DateTime signedAt;

  final int renewalDay;

  final bool autoRenew;

  final bool isPaused;
  final DateTime? pausedUntil;

  final bool isCancelled;
  final DateTime? cancelledAt;

  const Subscription({
    this.id,
    required this.userId,
    required this.name,
    required this.price,
    required this.paymentMethod,
    required this.signedAt,
    required this.renewalDay,
    required this.autoRenew,
    required this.isPaused,
    this.pausedUntil,
    required this.isCancelled,
    this.cancelledAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'price': price,
      'payment_method': paymentMethod,
      'signed_at': signedAt.toIso8601String(),
      'renewal_day': renewalDay,
      'auto_renew': autoRenew ? 1 : 0,
      'is_paused': isPaused ? 1 : 0,
      'paused_until': pausedUntil?.toIso8601String(),
      'is_cancelled': isCancelled ? 1 : 0,
      'cancelled_at': cancelledAt?.toIso8601String(),
    };
  }

  factory Subscription.fromMap(
    Map<String, dynamic> map,
  ) {
    return Subscription(
      id: map['id'],
      userId: map['user_id'],
      name: map['name'],
      price: (map['price'] as num).toDouble(),
      paymentMethod: map['payment_method'],
      signedAt: DateTime.parse(map['signed_at']),
      renewalDay: map['renewal_day'],
      autoRenew: map['auto_renew'] == 1,
      isPaused: map['is_paused'] == 1,
      pausedUntil: map['paused_until'] != null ? DateTime.parse(map['paused_until']) : null,
      isCancelled: map['is_cancelled'] == 1,
      cancelledAt: map['cancelled_at'] != null ? DateTime.parse(map['cancelled_at']) : null,);
  }

  Subscription copyWith({
    int? id,
    int? userId,
    String? name,
    double? price,
    String? paymentMethod,
    DateTime? signedAt,
    int? renewalDay,
    bool? autoRenew,
    bool? isPaused,
    DateTime? pausedUntil,
    bool? isCancelled,
    DateTime? cancelledAt,
  }) {
    return Subscription(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      price: price ?? this.price,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      signedAt: signedAt ?? this.signedAt,
      renewalDay: renewalDay ?? this.renewalDay,
      autoRenew: autoRenew ?? this.autoRenew,
      isPaused: isPaused ?? this.isPaused,
      pausedUntil: pausedUntil ?? this.pausedUntil,
      isCancelled: isCancelled ?? this.isCancelled,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }
}

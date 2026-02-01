class AccountModel {
  final String id;
  final String issuer;
  final String accountName;
  final String secret;
  final int period;
  final int digits;

  AccountModel({
    required this.id,
    required this.issuer,
    required this.accountName,
    required this.secret,
    this.period = 30,
    this.digits = 6,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'issuer': issuer,
      'accountName': accountName,
      'secret': secret,
      'period': period,
      'digits': digits,
    };
  }

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id'],
      issuer: json['issuer'] ?? '',
      accountName: json['accountName'],
      secret: json['secret'],
      period: json['period'] ?? 30,
      digits: json['digits'] ?? 6,
    );
  }
}
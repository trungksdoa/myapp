class PaymentQr {
  // class PaymentQr? {
  final String qrCode;
  final int amount;
  final String bankName;
  final String accountNumber;
  final String accountHolder;

  PaymentQr({
    required this.qrCode,
    required this.amount,
    required this.bankName,
    required this.accountNumber,
    required this.accountHolder,
  });
}

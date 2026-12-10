class AppError {
  String message1;
  String? message2;
  int code;
  AppError({
    required this.message1,
    this.message2,
    this.code = 400,
  });

  static AppError common() {
    return AppError(message1: "Error with the Wallet / System",message2: 'Notify System Support');
  }
}

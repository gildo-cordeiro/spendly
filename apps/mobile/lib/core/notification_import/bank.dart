enum Bank {
  itau('Itaú', 'com.itau'),
  nubank('Nubank', 'com.nu.production');

  const Bank(this.label, this.packageName);

  final String label;
  final String packageName;

  static Bank? fromPackage(String packageName) {
    for (final bank in values) {
      if (bank.packageName == packageName) {
        return bank;
      }
    }
    return null;
  }
}

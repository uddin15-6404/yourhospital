class Helpers {
  static String truncate(String value, {int max = 50}) {
    if (value.length <= max) return value;
    return '${value.substring(0, max)}â€¦';
  }
}

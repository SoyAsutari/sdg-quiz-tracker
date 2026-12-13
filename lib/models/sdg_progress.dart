class SdgProgress {
  final String name;
  final int completed;
  final int total;

  const SdgProgress(this.name, this.completed, this.total);

  double get fraction => total == 0 ? 0 : completed / total;
}
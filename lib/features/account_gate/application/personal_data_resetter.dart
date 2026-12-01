abstract interface class PersonalDataResetter {
  Future<void> resetPersonalData();
}

final class NoopPersonalDataResetter implements PersonalDataResetter {
  const NoopPersonalDataResetter();

  @override
  Future<void> resetPersonalData() async {}
}

final class CompositePersonalDataResetter implements PersonalDataResetter {
  const CompositePersonalDataResetter(this._resetters);

  final List<Future<void> Function()> _resetters;

  /// Runs every resetter even when one fails, so a single broken store never
  /// leaves the others behind. The first failure is thrown afterwards.
  @override
  Future<void> resetPersonalData() async {
    (Object, StackTrace)? failure;
    for (final reset in _resetters) {
      try {
        await reset();
      } on Object catch (error, stackTrace) {
        failure ??= (error, stackTrace);
      }
    }
    if (failure != null) Error.throwWithStackTrace(failure.$1, failure.$2);
  }
}

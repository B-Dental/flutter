/// Lets open pages reload after a record is deleted elsewhere.
class RefreshBus {
  static final _pages =
      <Object, ({Future<void> Function() reload, String? record})>{};

  /// [record] names what a details page shows, for example "visit/3".
  static void add(Object owner, Future<void> Function() reload,
          {String? record}) =>
      _pages[owner] = (reload: reload, record: record);

  static void remove(Object owner) => _pages.remove(owner);

  /// Reloads every open page except those showing the [deleted] record.
  static void reloadAfterDelete(String deleted) {
    for (final page in _pages.values.toList()) {
      if (page.record != deleted) page.reload();
    }
  }
}

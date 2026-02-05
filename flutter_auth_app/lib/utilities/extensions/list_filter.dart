/// Extension on Stream of List to filter items based on a condition
extension ListFilter<T> on Stream<List<T>> {
  /// Filters the stream of lists by applying a predicate to each item
  /// 
  /// Returns a new stream that contains only items where the predicate returns true
  Stream<List<T>> filter(bool Function(T) predicate) {
    return map((list) => list.where(predicate).toList());
  }
}

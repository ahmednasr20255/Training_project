/// Abstract base class for counter events
abstract class CounterEvent {
  /// The string value to parse and use for the operation
  final String value;

  /// Creates a CounterEvent with the given value
  const CounterEvent(this.value);
}

/// Event to increment the counter by the parsed value
class CounterIncrementEvent extends CounterEvent {
  /// Creates a CounterIncrementEvent with the given value
  const CounterIncrementEvent(super.value);

  @override
  String toString() => 'CounterIncrementEvent(value: $value)';
}

/// Event to decrement the counter by the parsed value
class CounterDecrementEvent extends CounterEvent {
  /// Creates a CounterDecrementEvent with the given value
  const CounterDecrementEvent(super.value);

  @override
  String toString() => 'CounterDecrementEvent(value: $value)';
}

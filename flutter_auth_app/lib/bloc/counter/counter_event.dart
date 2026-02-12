abstract class CounterEvent {
  final String value;
  const CounterEvent(this.value);
}

class CounterIncrementEvent extends CounterEvent {
  const CounterIncrementEvent(super.value);

  @override
  String toString() => 'CounterIncrementEvent(value: $value)';
}

class CounterDecrementEvent extends CounterEvent {
  const CounterDecrementEvent(super.value);

  @override
  String toString() => 'CounterDecrementEvent(value: $value)';
}

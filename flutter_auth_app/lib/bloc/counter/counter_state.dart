/// Abstract base class for counter states
abstract class CounterState {
  const CounterState();
}

/// State representing a valid counter value
class CounterStateValid extends CounterState {
  /// The current counter value
  final int value;

  /// Creates a CounterStateValid with the given value
  const CounterStateValid(this.value);

  @override
  String toString() => 'CounterStateValid(value: $value)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CounterStateValid &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;
}

/// State representing an invalid number input
class CounterStateInvalidNumber extends CounterState {
  /// The invalid input string that was provided
  final String invalidInput;

  /// Creates a CounterStateInvalidNumber with the given invalid input
  const CounterStateInvalidNumber(this.invalidInput);

  @override
  String toString() => 'CounterStateInvalidNumber(invalidInput: $invalidInput)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CounterStateInvalidNumber &&
          runtimeType == other.runtimeType &&
          invalidInput == other.invalidInput;

  @override
  int get hashCode => invalidInput.hashCode;
}

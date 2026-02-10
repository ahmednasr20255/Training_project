import 'package:bloc/bloc.dart';
import 'counter_event.dart';
import 'counter_state.dart';

/// BLoC for managing counter state
/// 
/// Handles increment and decrement events by parsing string input
/// Emits CounterStateInvalidNumber when input is not a valid integer
class CounterBloc extends Bloc<CounterEvent, CounterState> {
  /// Initial counter value
  int _currentValue = 0;

  /// Creates a CounterBloc with initial state
  CounterBloc() : super(const CounterStateValid(0)) {
    // Register event handlers
    on<CounterIncrementEvent>(_onIncrement);
    on<CounterDecrementEvent>(_onDecrement);
  }

  /// Handles increment events
  void _onIncrement(
    CounterIncrementEvent event,
    Emitter<CounterState> emit,
  ) {
    final parsedValue = _parseValue(event.value);
    
    if (parsedValue == null) {
      emit(CounterStateInvalidNumber(event.value));
      return;
    }

    _currentValue += parsedValue;
    emit(CounterStateValid(_currentValue));
  }

  /// Handles decrement events
  void _onDecrement(
    CounterDecrementEvent event,
    Emitter<CounterState> emit,
  ) {
    final parsedValue = _parseValue(event.value);
    
    if (parsedValue == null) {
      emit(CounterStateInvalidNumber(event.value));
      return;
    }

    _currentValue -= parsedValue;
    emit(CounterStateValid(_currentValue));
  }

  /// Parses a string value to an integer
  /// 
  /// Returns null if the string is not a valid integer
  int? _parseValue(String value) {
    if (value.trim().isEmpty) {
      return null;
    }
    
    return int.tryParse(value.trim());
  }
}

/// F/S + two capacity digits + control type (1=timer, 3=flow).
class ValveModel {
  const ValveModel(this.series, this.capacity, this.isFlow);

  final String series;
  final int capacity;
  final bool isFlow;
  bool get isThreePort => series == 'F';
  String get code => '$series${capacity.toString().padLeft(2, '0')}${isFlow ? 3 : 1}';
  String get typeLabel => 'Van ${isThreePort ? 3 : 5} cửa ${isFlow ? 'lưu lượng' : 'timer'}';
  String get label => '$typeLabel - $code ($capacity m³)';

  static ValveModel? parse(String? code) {
    if (code == null) return null;
    final match = RegExp(r'^([FS])(\d{2})([13])$').firstMatch(code.trim().toUpperCase());
    if (match == null) return null;
    final capacity = int.parse(match.group(2)!);
    if (capacity == 0) return null;
    return ValveModel(match.group(1)!, capacity, match.group(3) == '3');
  }

  // Existing firmware MODEL:1..4 selects the family/control type only.
  // Capacity belongs to the installed firmware, not this command.
  int get firmwareType => (isThreePort ? 0 : 2) + (isFlow ? 2 : 1);

  static Map<String, String> choicesForCapacity(int capacity) => {
    for (final series in ['F', 'S'])
      for (final isFlow in [false, true])
        ValveModel(series, capacity, isFlow).code:
            ValveModel(series, capacity, isFlow).label,
  };

  static final Map<String, String> commonChoices = {
    for (final capacity in [2, 4, 10]) ...choicesForCapacity(capacity),
  };

  static String describe(String? code) => parse(code)?.label ?? code ?? '';
}

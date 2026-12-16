import 'package:flutter_test/flutter_test.dart';
import 'package:van_test/constants.dart';
import 'package:van_test/models/valve_model.dart';
import 'package:van_test/models/van.dart';

void main() {
  test('capacity and timer/flow are independent across F/S families', () {
    for (final capacity in [2, 4, 10, 25, 99]) {
      for (final family in ['F', 'S']) {
        for (final flow in [false, true]) {
          final model = ValveModel(family, capacity, flow);
          final parsed = ValveModel.parse(model.code)!;
          expect(parsed.capacity, capacity);
          expect(isFlowValveModel(model.code), flow);
          expect(maxPositionsForModel(model.code), family == 'F' ? 3 : 5);
          expect(ValveModel.describe(model.code), contains('$capacity m³'));
          expect(model.firmwareType, (family == 'F' ? 0 : 2) + (flow ? 2 : 1));
        }
      }
    }
  });

  test('F position 3 means rinse regardless of capacity', () {
    expect(modeForPosition('F023', 3)?.name, 'Rửa Xuôi');
    expect(modeForPosition('F103', 3)?.name, 'Rửa Xuôi');
    expect(modeForPosition('S103', 3)?.name, 'Hoàn Nguyên');
  });

  test('picker offers 2, 4 and 10 m³ with timer and flow', () {
    expect(Van.modelLabels.length, 12);
    expect(Van.modelLabels['F021'], 'Van 3 cửa timer - F021 (2 m³)');
    expect(Van.modelLabels['F043'], 'Van 3 cửa lưu lượng - F043 (4 m³)');
    expect(Van.modelLabels['S103'], 'Van 5 cửa lưu lượng - S103 (10 m³)');
    expect(ValveModel.parse(' f023 ')?.code, 'F023');
  });

  test('malformed or zero-capacity models are not interpreted', () {
    for (final code in [null, '', 'F001', 'F024', 'X021', '5023', 'F021x']) {
      expect(ValveModel.parse(code), isNull);
    }
  });
}

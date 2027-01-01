import 'package:flutter_test/flutter_test.dart';
import 'package:brewlog/fmt.dart';

void main() {
  test('rupiah formatting groups thousands', () {
    expect(rp(10000), 'Rp10.000');
    expect(rp(485000), 'Rp485.000');
    expect(rp(1000000), 'Rp1.000.000');
  });

  test('date labels', () {
    expect(timeLabel(DateTime(2025, 6, 17, 8, 5)), '08:05');
    expect(shortDay(DateTime(2025, 6, 17)), '17 Jun');
  });
}

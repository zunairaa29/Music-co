import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/features/listening/services/listening_repository.dart';

void main() {
  group('ListeningRepository.validatePositionMs', () {
    test('accepts zero and positive positions', () {
      expect(ListeningRepository.validatePositionMs(0), isNull);
      expect(ListeningRepository.validatePositionMs(12500), isNull);
    });

    test('rejects negative positions', () {
      expect(ListeningRepository.validatePositionMs(-1), isNotNull);
    });
  });
}

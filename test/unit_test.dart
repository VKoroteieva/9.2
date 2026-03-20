import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/utils/validator.dart';

void main() {
  group('Validator Unit Tests (PR 9.1)', () {
    test('Email validation tests', () {
      expect(Validator.validateEmail(''), 'Email cannot be empty');
      expect(Validator.validateEmail('invalid'), 'Enter a valid email');
      expect(Validator.validateEmail('user@test.com'), null);
    });

    test('Password validation tests', () {
      expect(Validator.validatePassword(''), 'Password cannot be empty');
      expect(Validator.validatePassword('123'),
          'Password must be at least 6 characters');
      expect(Validator.validatePassword('123456'), null);
    });
  });
}

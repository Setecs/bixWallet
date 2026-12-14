import 'package:email_validator/email_validator.dart';

class Validators {
  const Validators._();
  static phoneNumberValidator(String number, String countryCode) {
    int totalLength = number.length + countryCode.length;

    if (totalLength > 15) {
      return "Enter a valid number";
    } else if (number.isEmpty) {
      return "This field can't be empty";
    }
  }

  static passwordValidator(String password) {
    if (password.isEmpty) {
      return 'You must enter PIN';
    } else if (password.length != 8) {
      return 'PIN should be of 8 digits';
    }
  }

  static passwordConfirmValidator(String password, String confirmPassword) {
    if (password != confirmPassword) {
      return "Password doesn't match";
    }
  }

  static emailValidator(String email) {
    if (!EmailValidator.validate(email)) {
      return "Enter a valid email";
    }
  }

  static optionalEmailValidator(String email) {
    if (email.isEmpty) {
      return;
    }
    if (!EmailValidator.validate(email)) {
      return "Enter a valid email";
    }
  }

  static emptyAmountValidator(String value) {
    if (value.isEmpty) {
      return "This field can't be empty";
    } else if (double.parse(value) <= 0) {
      return "The amount should be greater than zero";
    }
  }

  static accountNumberValidator(String value) {
    if (value.isEmpty) {
      return "This field can't be empty";
    }
  }

  static routinNumberValidator(String value) {
    if (value.isEmpty) {
      return "This field can't be empty";
    } else if (!RegExp(r'^\d{9}$').hasMatch(value.trim())) {
      return "Routing number must be nine digits!";
    }
  }

  static emptyValidator(String value) {
    if (value.isEmpty) {
      return "This field can't be empty";
    }
  }

  static mobileValidator(String value) {
    if (value.isEmpty) {
      return null;
    }
    if (value.length != 10) {
      return "Mobile number should be of 10 digits";
    }
  }

  static inValidValidator(String value, String title) {
    if (value.isEmpty) {
      return "Incorrect $title";
    }
  }
}

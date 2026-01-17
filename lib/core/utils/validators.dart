class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirm password is required';
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }

    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }

    return null;
  }

  // Group name validation
  static String? validateGroupName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Group name is required';
    }

    if (value.length < 3) {
      return 'Group name must be at least 3 characters';
    }

    return null;
  }

  // Amount validation
  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }

    final doubleValue = double.tryParse(value);
    if (doubleValue == null) {
      return 'Enter a valid number';
    }

    if (doubleValue <= 0) {
      return 'Amount must be greater than zero';
    }

    return null;
  }

  // Meal count validation
  static String? validateMealCount(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Optional field
    }

    final doubleValue = double.tryParse(value);
    if (doubleValue == null) {
      return 'Enter a valid number';
    }

    if (doubleValue < 0) {
      return 'Meal count cannot be negative';
    }

    if (doubleValue > 10) {
      return 'Meal count seems too high';
    }

    return null;
  }

  // Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
}
/// Input validation utilities
class Validators {
  Validators._();

  /// Validate wallet address (basic Solana address validation)
  /// Solana addresses are base58 encoded, 32-44 characters
  static String? validateWalletAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Wallet address is required';
    }

    // Basic validation for Solana address format
    final addressRegex = RegExp(r'^[1-9A-HJ-NP-Za-km-z]{32,44}$');
    if (!addressRegex.hasMatch(value)) {
      return 'Invalid wallet address format';
    }

    return null;
  }

  /// Validate username
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Username is optional
    }

    if (value.length < 3) {
      return 'Username must be at least 3 characters';
    }

    if (value.length > 30) {
      return 'Username must be less than 30 characters';
    }

    // Username can only contain letters, numbers, and underscores
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!usernameRegex.hasMatch(value)) {
      return 'Username can only contain letters, numbers, and underscores';
    }

    return null;
  }

  /// Validate display name
  static String? validateDisplayName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Display name is required';
    }

    if (value.length < 2) {
      return 'Display name must be at least 2 characters';
    }

    if (value.length > 50) {
      return 'Display name must be less than 50 characters';
    }

    return null;
  }

  /// Validate message content
  static String? validateMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Message cannot be empty';
    }

    if (value.length > 10000) {
      return 'Message is too long (max 10,000 characters)';
    }

    return null;
  }

  /// Validate group name
  static String? validateGroupName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Group name is required';
    }

    if (value.length < 3) {
      return 'Group name must be at least 3 characters';
    }

    if (value.length > 100) {
      return 'Group name must be less than 100 characters';
    }

    return null;
  }

  /// Validate channel username
  static String? validateChannelUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Channel username is required';
    }

    if (value.length < 5) {
      return 'Channel username must be at least 5 characters';
    }

    if (value.length > 50) {
      return 'Channel username must be less than 50 characters';
    }

    // Channel username can only contain lowercase letters, numbers, and underscores
    final channelRegex = RegExp(r'^[a-z0-9_]+$');
    if (!channelRegex.hasMatch(value)) {
      return 'Channel username can only contain lowercase letters, numbers, and underscores';
    }

    return null;
  }

  /// Validate SOL amount
  static String? validateSolAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }

    final amount = double.tryParse(value);
    if (amount == null) {
      return 'Invalid amount';
    }

    if (amount <= 0) {
      return 'Amount must be greater than 0';
    }

    if (amount > 1000000) {
      return 'Amount is too large';
    }

    return null;
  }

  /// Check if string is empty or null
  static bool isEmpty(String? value) {
    return value == null || value.trim().isEmpty;
  }

  /// Check if string is not empty
  static bool isNotEmpty(String? value) {
    return !isEmpty(value);
  }
}

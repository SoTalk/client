import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Generate Wallet Use Case
/// Creates a new Solana wallet with mnemonic phrase
@lazySingleton
class GenerateWallet {
  final AuthRepository repository;

  GenerateWallet(this.repository);

  Future<Either<Failure, ({User user, String mnemonic})>> call({
    required String username,
    String? referralCode,
  }) async {
    return await repository.generateWallet(
      username: username,
      referralCode: referralCode,
    );
  }
}

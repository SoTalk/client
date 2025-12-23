import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/get_my_referral_code.dart';
import '../../domain/usecases/get_my_referral_history.dart';
import '../../domain/usecases/get_my_referral_stats.dart';
import '../../domain/usecases/validate_referral_code.dart';
import 'referral_event.dart';
import 'referral_state.dart';

/// Bloc for managing referral state
@injectable
class ReferralBloc extends Bloc<ReferralEvent, ReferralState> {
  final GetMyReferralCode _getMyReferralCode;
  final GetMyReferralStats _getMyReferralStats;
  final GetMyReferralHistory _getMyReferralHistory;
  final ValidateReferralCode _validateReferralCode;

  ReferralBloc(
    this._getMyReferralCode,
    this._getMyReferralStats,
    this._getMyReferralHistory,
    this._validateReferralCode,
  ) : super(const ReferralInitial()) {
    on<LoadReferralCodeEvent>(_onLoadReferralCode);
    on<LoadReferralStatsEvent>(_onLoadReferralStats);
    on<LoadReferralHistoryEvent>(_onLoadReferralHistory);
    on<ValidateReferralCodeEvent>(_onValidateReferralCode);
  }

  Future<void> _onLoadReferralCode(
    LoadReferralCodeEvent event,
    Emitter<ReferralState> emit,
  ) async {
    emit(const ReferralLoading());

    final result = await _getMyReferralCode();

    result.fold(
      (failure) => emit(ReferralError(failure.message)),
      (referralCode) => emit(ReferralCodeLoaded(referralCode)),
    );
  }

  Future<void> _onLoadReferralStats(
    LoadReferralStatsEvent event,
    Emitter<ReferralState> emit,
  ) async {
    emit(const ReferralLoading());

    final result = await _getMyReferralStats();

    result.fold(
      (failure) => emit(ReferralError(failure.message)),
      (stats) => emit(ReferralStatsLoaded(stats)),
    );
  }

  Future<void> _onLoadReferralHistory(
    LoadReferralHistoryEvent event,
    Emitter<ReferralState> emit,
  ) async {
    emit(const ReferralLoading());

    final result = await _getMyReferralHistory(
      limit: event.limit,
      offset: event.offset,
    );

    result.fold(
      (failure) => emit(ReferralError(failure.message)),
      (history) => emit(ReferralHistoryLoaded(history)),
    );
  }

  Future<void> _onValidateReferralCode(
    ValidateReferralCodeEvent event,
    Emitter<ReferralState> emit,
  ) async {
    emit(const ReferralLoading());

    final result = await _validateReferralCode(event.code);

    result.fold(
      (failure) => emit(ReferralError(failure.message)),
      (isValid) => emit(ReferralCodeValidated(isValid)),
    );
  }
}

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/referral_code_model.dart';
import '../models/referral_history_model.dart';
import '../models/referral_stats_model.dart';

/// Referral API endpoints
@lazySingleton
class ReferralApi {
  final Dio _dio;

  ReferralApi(this._dio);

  /// Get user's referral code
  /// GET /api/v1/referrals/my-code
  Future<ReferralCodeModel> getMyReferralCode() async {
    final response = await _dio.get(ApiConstants.referralMyCode);
    return ReferralCodeModel.fromJson(response.data);
  }

  /// Get referral statistics
  /// GET /api/v1/referrals/stats
  Future<ReferralStatsModel> getMyReferralStats() async {
    final response = await _dio.get(ApiConstants.referralStats);
    return ReferralStatsModel.fromJson(response.data);
  }

  /// Get referral history
  /// GET /api/v1/referrals/history
  Future<ReferralHistoryModel> getMyReferralHistory({
    int? limit,
    int? offset,
  }) async {
    final response = await _dio.get(
      ApiConstants.referralHistory,
      queryParameters: {
        if (limit != null) 'limit': limit,
        if (offset != null) 'offset': offset,
      },
    );
    return ReferralHistoryModel.fromJson(response.data);
  }

  /// Validate a referral code
  /// POST /api/v1/referrals/validate
  Future<Map<String, dynamic>> validateReferralCode(String code) async {
    final response = await _dio.post(
      ApiConstants.referralValidate,
      data: {'code': code},
    );
    return response.data as Map<String, dynamic>;
  }
}

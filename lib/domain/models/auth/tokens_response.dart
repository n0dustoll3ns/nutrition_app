import 'package:equatable/equatable.dart';

class TokensResponse extends Equatable {
  final String accessToken;
  final String refreshToken;

  const TokensResponse({required this.accessToken, required this.refreshToken});

  factory TokensResponse.fromJson(Map<String, dynamic> json) {
    return TokensResponse(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'access_token': accessToken, 'refresh_token': refreshToken};
  }

  @override
  List<Object?> get props => [accessToken, refreshToken];
}

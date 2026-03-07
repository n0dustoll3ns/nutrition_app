import 'package:equatable/equatable.dart';

class TokensResponse extends Equatable {
  final String accessToken;
  final String refreshToken;

  const TokensResponse({required this.accessToken, required this.refreshToken});

  factory TokensResponse.fromJson(Map<String, dynamic> json) {
    return TokensResponse(
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'accessToken': accessToken, 'refreshToken': refreshToken};
  }

  @override
  List<Object?> get props => [accessToken, refreshToken];
}

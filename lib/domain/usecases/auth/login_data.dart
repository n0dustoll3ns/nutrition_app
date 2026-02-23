import 'package:equatable/equatable.dart';

class LoginData extends Equatable {
  final String bearerToken;
  final String? additionalProp2;
  final String? additionalProp3;

  bool get isEmpty =>
      bearerToken.isEmpty &&
      (additionalProp2?.isEmpty ?? true) &&
      (additionalProp3?.isEmpty ?? true);

  const LoginData({
    required this.bearerToken,
    required this.additionalProp2,
    required this.additionalProp3,
  });

  factory LoginData.empty() =>
      LoginData(bearerToken: '', additionalProp2: '', additionalProp3: '');

  @override
  List<Object?> get props => [bearerToken, additionalProp2, additionalProp3];

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      "bearer_token": bearerToken,
      "additionalProp2": additionalProp2,
      "additionalProp3": additionalProp3,
    };
  }

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      bearerToken: json['bearer_token'],
      additionalProp2: json['additionalProp2'],
      additionalProp3: json['additionalProp3'],
    );
  }
}

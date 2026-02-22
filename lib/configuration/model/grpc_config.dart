import 'package:equatable/equatable.dart';

abstract class GrpcConfig extends Equatable {
  const GrpcConfig(
    // this.countryCode
  );

  // final CountriesCode countryCode;

  String get baseUrl => getApiRoot(
    // countryCode
  );

  String getApiRoot(
    // CountriesCode countryCode
  );

  @override
  List<Object?> get props => [
    // countryCode
  ];

  @override
  bool? get stringify => true;

  GrpcConfig copyWith(
    // {CountriesCode? countryCode}
  );
}

class GrpcConfigTest extends GrpcConfig {
  const GrpcConfigTest(
    // super.countryCode
  );

  @override
  String getApiRoot(
    // CountriesCode countryCode
  ) {
    // switch (countryCode) {
    //   case CountriesCode.rus:
    return 'http://localhost:8083';
    // case CountriesCode.blr:;
    //   return 'https://test-wms-bffweb.insight.by/';
    // case CountriesCode.kaz:;
    //   return 'https://test-wms-bffweb.insight.kz/';
    // case CountriesCode.uae:;
    //   return 'https://test-wms-bffweb.insight.ae/';
    // case CountriesCode.qat:;
    //   return 'https://test-wms-bffweb.insight.qa/';
    // case CountriesCode.sau:;
    //   return 'https://test-wms-bffweb.insight.sa/';
    // }
  }

  @override
  GrpcConfig copyWith(
    // {CountriesCode? countryCode}
  ) {
    return GrpcConfigTest(
      // countryCode ?? this.countryCode
    );
  }
}

class GrpcConfigProd extends GrpcConfig {
  const GrpcConfigProd(
    // super.countryCode
  );

  @override
  String getApiRoot(
    // CountriesCode countryCode
  ) {
    // switch (countryCode) {
    //   case CountriesCode.rus:
    return 'https://wms-bffweb.insight.ru/';
    //   case CountriesCode.blr:
    //     return 'https://wms-bffweb.insight.by/';
    //   case CountriesCode.kaz:
    //     return 'https://wms-bffweb.insight.kz/';
    //   case CountriesCode.uae:
    //     return 'https://wms-bffweb.insight.ae/';
    //   case CountriesCode.qat:
    //     return 'https://wms-bffweb.insight.qa/';
    //   case CountriesCode.sau:
    //     return 'https://wms-bffweb.insight.sa/';
    // }
  }

  @override
  GrpcConfig copyWith(
    // {CountriesCode? countryCode}
  ) {
    return GrpcConfigProd(
      // countryCode ?? this.countryCode
    );
  }
}

class GrpcConfigPreprod extends GrpcConfig {
  const GrpcConfigPreprod(
    // super.countryCode
  );

  @override
  String getApiRoot(
    // CountriesCode countryCode
  ) {
    // switch (countryCode) {
    //   case CountriesCode.rus:
    return 'https://preprod-wms-bffweb.insight.ru/';
    //   case CountriesCode.blr:
    //     return 'https://preprod-wms-bffweb.insight.by/';
    //   case CountriesCode.kaz:
    //     return 'https://preprod-wms-bffweb.insight.kz/';
    //   case CountriesCode.uae:
    //     return 'https://preprod-wms-bffweb.insight.ae/';
    //   case CountriesCode.qat:
    //     return 'https://preprod-wms-bffweb.insight.qa/';
    //   case CountriesCode.sau:
    //     return 'https://preprod-wms-bffweb.insight.sa/';
    // }
  }

  @override
  GrpcConfig copyWith(
    // {CountriesCode? countryCode}
  ) {
    return GrpcConfigPreprod(
      // countryCode ?? this.countryCode
    );
  }
}

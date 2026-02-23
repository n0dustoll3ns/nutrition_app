sealed class IRestConfig {
  String get url;

  const IRestConfig();
}

class DevRestConfig extends IRestConfig {
  @override
  String get url => 'http://localhost:8083';

  const DevRestConfig();
}

// class ProdRestConfig extends IRestConfig {
//   @override
  // String get url => 'http://localhost:8083';

//   const ProdRestConfig();
// }

abstract interface class IRestRepository {
  void setToken(String token);
  void setOnTokenRefreshCallback(Future<void> Function() callback);

  Future<String?> getRequest({required String url, Map<String, String>? headers, int requestTimeout = 30});
  Future<String?> deleteRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30});
  Future<String?> postRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30});
  Future<String?> putRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30});
  Future<String?> patchRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30});
  Future<String?> multipartRequest({
    required String url,
    required List<int> bytes,
    Map<String, String>? headers,
    Map<String, String>? body,
    int requestTimeout = 30,
  });
}

enum ApiMethod {
  post,
  get,
  put,
  patch,
  delete;
}

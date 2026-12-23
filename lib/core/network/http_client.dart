import 'package:http/http.dart' as http;

class HttpClient {
  HttpClient._();

  static http.Client create() => http.Client();
}


import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'http://10.0.2.2/EcoReward/backend/api';

  static String? authToken;

  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        if (authToken != null)
          'Authorization': 'Bearer $authToken',
      };

  // LOGIN
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login.php'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final result =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (result['success'] == true) {
      authToken = result['token']?.toString();
    }

    return result;
  }

  // SUBMIT RECYCLING
  static Future<Map<String, dynamic>> submitRecycling(
    int userId,
    int categoryId,
    double quantity,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/submit_recycling.php'),
      headers: headers,
      body: jsonEncode({
        'category_id': categoryId,
        'quantity_kg': quantity,
      }),
    );

    return jsonDecode(response.body);
  }

  // GET MY SUBMISSIONS
  static Future<Map<String, dynamic>> getMySubmissions(
    int userId,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/my_submissions.php'),
      headers: headers,
    );

    return jsonDecode(response.body);
  }

  // GET ALL SUBMISSIONS
  static Future<Map<String, dynamic>> getAllSubmissions() async {
    final response = await http.get(
      Uri.parse('$baseUrl/all_submissions.php'),
      headers: headers,
    );

    return jsonDecode(response.body);
  }

  // REVIEW SUBMISSION

static Future<Map<String, dynamic>> reviewSubmission(
  int submissionId,
  String action,
  String notes,
) async {
  final response = await http.post(
    Uri.parse('$baseUrl/review_submission.php'),
    headers: headers,
    body: jsonEncode({
      'submission_id': submissionId,
      'action': action,
      'notes': notes,
    }),
  );

  return jsonDecode(response.body);
}
}
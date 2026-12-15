import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

/// Validation rule for a parameter.
class ValidationRule {
  final String type;
  final bool required;
  final num? min;
  final num? max;
  final int? minLength;
  final int? maxLength;
  final String? format;
  final List<String>? enumValues;

  const ValidationRule({
    required this.type,
    required this.required,
    this.min,
    this.max,
    this.minLength,
    this.maxLength,
    this.format,
    this.enumValues,
  });
}

/// Exception thrown when parameter validation fails.
class DtclookupValidationException implements Exception {
  final List<String> errors;

  DtclookupValidationException(this.errors);

  @override
  String toString() => 'DtclookupValidationException: ${errors.join("; ")}';
}

/// Format validation patterns.
final _formatPatterns = {
  'email': RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$'),
  'url': RegExp(r'^https?://.+'),
  'ip': RegExp(r'^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$|^([0-9a-fA-F]{1,4}:){7}[0-9a-fA-F]{1,4}$'),
  'date': RegExp(r'^\d{4}-\d{2}-\d{2}$'),
  'hexColor': RegExp(r'^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$'),
};

/// DTC Lookup API client.
///
/// For more information, visit: https://apiverve.com/marketplace/dtclookup?utm_source=dart&utm_medium=referral&utm_content=readme
///
/// Parameters:
/// * [code] (required) - The OBD-II trouble code: P, B, C or U followed by four characters, for example P0301, U0100 or P2BAC. A VAG (VW, Audi, SEAT, Skoda, Cupra) 5-digit code is also accepted, for example 00532, or 16684 for P0300, and so are a BMW hex fault code such as 2A82 or 480A14 (with make=BMW, MINI or Rolls-Royce) a Porsche control-unit code such as 00C102 (with make=Porsche), a Mercedes-Benz truck code such as 4642 (with make=Mercedes-Benz Trucks), a Tesla alert id such as BMS_a001, a Renault DF number such as DF001 (with make=Renault), a PSA hex code such as 7150 (with make=Peugeot, Citroën or DS), a truck or bus code in its maker's format such as 03813 (MAN), 0111 (Iveco), EMS 53 (Scania), MID 128 PID 84 (Volvo or Renault Trucks) or BS 1234 (Daimler Buses), a motorcycle service code such as 1-1 (Honda Motorcycles) or C11 (Suzuki Motorcycles), and a J1939 fault as SPN 110 FMI 0, 110-0, 110/0 or SPN 110. A 2-digit UDS failure type may follow the code, for example P0420-13 [maxLength: 64]
/// * [make] - The vehicle make, for carmaker-specific codes, for example Ford, Chevrolet, Toyota, Hyundai, BYD, Porsche, Peugeot or Land Rover. Brands that share a code list answer from it, so Audi, SEAT and Skoda use the Volkswagen list , Lexus uses Toyota's, Kia uses Hyundai's , Citroën and DS use Peugeot's, MINI and Rolls-Royce use BMW's, Dacia uses Renault's, Lynk & Co uses Geely's, Roewe and Maxus use MG's, Lancia uses Fiat's, Vauxhall is Opel, and Renault Trucks and Volvo Trucks share theirs. Trucks, buses and motorcycles have their own makes, for example MAN, Scania, Volvo Trucks, Daimler Buses (or Setra), Honda Motorcycles and Yamaha. Required for BMW hex codes, Porsche control-unit codes, Mercedes-Benz truck codes, Renault DF numbers, PSA hex codes and the truck, bus and motorcycle formats [maxLength: 40]
/// * [lang] - Language of the title, description, causes and symptoms of generic codes
class DtclookupClient {
  final String apiKey;
  final String baseUrl;
  final http.Client _httpClient;

  /// Validation rules for parameters.
  static final Map<String, ValidationRule> _validationRules = <String, ValidationRule>{
    'code': ValidationRule(type: 'string', required: true, maxLength: 64),
    'make': ValidationRule(type: 'string', required: false, maxLength: 40),
    'lang': ValidationRule(type: 'string', required: false),
  };

  DtclookupClient(this.apiKey, {
    this.baseUrl = 'https://api.apiverve.com/v1/dtclookup',
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  /// Validates parameters against defined rules.
  /// Throws [DtclookupValidationException] if validation fails.
  void _validateParams(Map<String, dynamic> params) {
    final errors = <String>[];

    for (final entry in _validationRules.entries) {
      final paramName = entry.key;
      final rule = entry.value;
      final value = params[paramName];

      // Check required
      if (rule.required && (value == null || (value is String && value.isEmpty))) {
        errors.add('Required parameter [$paramName] is missing');
        continue;
      }

      if (value == null) continue;

      // Type-specific validation
      if (rule.type == 'integer' || rule.type == 'number') {
        final numValue = value is num ? value : num.tryParse(value.toString());
        if (numValue == null) {
          errors.add('Parameter [$paramName] must be a valid ${rule.type}');
          continue;
        }
        if (rule.min != null && numValue < rule.min!) {
          errors.add('Parameter [$paramName] must be at least ${rule.min}');
        }
        if (rule.max != null && numValue > rule.max!) {
          errors.add('Parameter [$paramName] must be at most ${rule.max}');
        }
      } else if (rule.type == 'string' && value is String) {
        if (rule.minLength != null && value.length < rule.minLength!) {
          errors.add('Parameter [$paramName] must be at least ${rule.minLength} characters');
        }
        if (rule.maxLength != null && value.length > rule.maxLength!) {
          errors.add('Parameter [$paramName] must be at most ${rule.maxLength} characters');
        }
        if (rule.format != null && _formatPatterns.containsKey(rule.format)) {
          if (!_formatPatterns[rule.format]!.hasMatch(value)) {
            errors.add('Parameter [$paramName] must be a valid ${rule.format}');
          }
        }
      }

      // Enum validation
      if (rule.enumValues != null && rule.enumValues!.isNotEmpty) {
        if (!rule.enumValues!.contains(value.toString())) {
          errors.add('Parameter [$paramName] must be one of: ${rule.enumValues!.join(", ")}');
        }
      }
    }

    if (errors.isNotEmpty) {
      throw DtclookupValidationException(errors);
    }
  }

  /// Execute a request to the DTC Lookup API.
  ///
  /// Parameters are validated before sending the request.
  Future<DtclookupResponse> execute(Map<String, dynamic> params) async {
    // Validate parameters
    _validateParams(params);
    if (apiKey.isEmpty) {
      throw DtclookupException('API key is required. Get your API key at: https://apiverve.com');
    }

    try {
      final uri = Uri.parse(baseUrl).replace(
        queryParameters: params.map((key, value) => MapEntry(key, value.toString())),
      );

      final response = await _httpClient.get(
        uri,
        headers: {
          'x-api-key': apiKey,
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return DtclookupResponse.fromJson(json);
      } else if (response.statusCode == 401) {
        throw DtclookupException('Invalid API key');
      } else if (response.statusCode == 404) {
        throw DtclookupException('Resource not found');
      } else {
        throw DtclookupException('API error: ${response.statusCode}');
      }
    } catch (e) {
      if (e is DtclookupException) rethrow;
      throw DtclookupException('Request failed: $e');
    }
  }


  /// Close the HTTP client.
  void close() {
    _httpClient.close();
  }
}

/// Exception thrown by the DTC Lookup API client.
class DtclookupException implements Exception {
  final String message;

  DtclookupException(this.message);

  @override
  String toString() => 'DtclookupException: $message';
}

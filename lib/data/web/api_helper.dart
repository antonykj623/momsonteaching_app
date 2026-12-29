import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:momsonteaching_app/views/utilities/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String baseurl = "https://mot.rangzza.in/api/";

class ApiHelper {


  String getRandomnumber() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }



  Future<String> _buildAuthorizationHeader() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString(Utils.token_key) ??"";

    if (token == null || token.trim().isEmpty) {
      return "";
    }

    String cleanToken = token.trim();
    return cleanToken.startsWith("Bearer ") ? cleanToken : "Bearer $cleanToken";
  }

  Uri _buildUri(String urlOrEndpoint, {Map<String, dynamic>? queryParams}) {
    String fullUrl = urlOrEndpoint.startsWith("http")
        ? urlOrEndpoint
        : baseurl +
        (urlOrEndpoint.startsWith("/")
            ? urlOrEndpoint.substring(1)
            : urlOrEndpoint);

    Uri uri = Uri.parse(fullUrl);
    if (queryParams != null && queryParams.isNotEmpty) {
      Map<String, String> params = {};
      queryParams.forEach((key, value) {
        if (value != null) {
          params[key] = value.toString();
        }
      });
      uri = uri.replace(queryParameters: {...uri.queryParameters, ...params});
    }
    return uri;
  }

  /// GET request returning raw JSON response body string
  Future<String> getApiResponse(
      String url, {
        Map<String, dynamic>? queryParams,
      }) async {
    String authHeader = await _buildAuthorizationHeader();
    Uri uri = _buildUri(url, queryParams: queryParams);

    Map<String, String> headers = {
      "Accept": "application/json",
      "Content-Type": "application/json",
      "Authorization": authHeader,
    };

    print(uri.toString());

    final response = await http.get(uri, headers: headers);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      developer.log(response.body, name: "API response");
      return response.body;
    } else {
      throw Exception(
        'Failed to load data: ${response.statusCode} - ${response.body}',
      );
    }
  }

  /// POST request supporting JSON Map or List (bulk arrays)
  Future<String> postApiResponse(
      String url,
      dynamic postData, {
        Map<String, dynamic>? queryParams,
        bool formUrlEncoded = false,
      }) async {
    String authHeader = await _buildAuthorizationHeader();
    Uri uri = _buildUri(url, queryParams: queryParams);

    print(uri.toString());
    print("parameters: " + postData.toString());

    Map<String, String> headers = {
      "Accept": "application/json",
      "Content-Type": formUrlEncoded
          ? "application/x-www-form-urlencoded"
          : "application/json",
      "Authorization": authHeader,
    };

    final dynamic encodedBody =
    formUrlEncoded ? postData : jsonEncode(postData);

    final response = await http.post(
      uri,
      headers: headers,
      body: encodedBody,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      developer.log(response.body, name: "API response");
      return response.body;
    } else {

      throw Exception(
        'Failed to post data: ${response.statusCode} - ${response.body}',
      );
    }
  }

  /// PUT request (set [useMethodOverride] = true if shared hosting blocks raw PUT)
  Future<String> putApiResponse(
      String url,
      Map<String, dynamic> putData, {
        Map<String, dynamic>? queryParams,
        bool useMethodOverride = true,
      }) async {
    String authHeader = await _buildAuthorizationHeader();
    Uri uri = _buildUri(url, queryParams: queryParams);

    Map<String, String> headers = {
      "Accept": "application/json",
      "Content-Type": "application/json",
      "Authorization": authHeader,
    };

    if (useMethodOverride) {
      Map<String, dynamic> payload = {
        ...putData,
        "_method": "PUT",
      };
      print(uri.toString());
      print("parameters (_method=PUT): " + payload.toString());

      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        developer.log(response.body, name: "API response");
        return response.body;
      } else {
        throw Exception(
          'Failed to update data: ${response.statusCode} - ${response.body}',
        );
      }
    } else {
      print(uri.toString());
      print("parameters (PUT): " + putData.toString());

      final response = await http.put(
        uri,
        headers: headers,
        body: jsonEncode(putData),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        developer.log(response.body, name: "API response");
        return response.body;
      } else {
        throw Exception(
          'Failed to update data: ${response.statusCode} - ${response.body}',
        );
      }
    }
  }

  /// DELETE request returning raw JSON response body string
  Future<String> deleteApiResponse(
      String url, {
        dynamic deleteData,
        Map<String, dynamic>? queryParams,
      }) async {
    String authHeader = await _buildAuthorizationHeader();
    Uri uri = _buildUri(url, queryParams: queryParams);

    print(uri.toString());
    if (deleteData != null) {
      print("parameters (DELETE): " + deleteData.toString());
    }

    Map<String, String> headers = {
      "Accept": "application/json",
      "Content-Type": "application/json",
      "Authorization": authHeader,
    };

    final response = await http.delete(
      uri,
      headers: headers,
      body: deleteData != null ? jsonEncode(deleteData) : null,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      developer.log(response.body, name: "API response");
      return response.body;
    } else {
      throw Exception(
        'Failed to delete data: ${response.statusCode} - ${response.body}',
      );
    }
  }


}
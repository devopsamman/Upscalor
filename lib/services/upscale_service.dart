import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import '../config/api_config.dart';

/// Service for upscaling images using image-upscaling.net API
/// Based on official API documentation: https://image-upscaling.net/api
class UpscaleService {
  /// Upload image to upscaling API
  /// Returns the response body as string
  /// Accepts either File (mobile) or XFile (web/mobile)
  static Future<String?> uploadImage(
    dynamic imageFile, {
    required String model,
    required int scale,
    bool useFaceEnhance = false,
    String? prompt,
    double? creativity,
  }) async {
    try {
      print(
          'Starting upload - Model: $model, Scale: $scale, Platform: ${kIsWeb ? 'Web' : 'Mobile'}');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.uploadEndpoint}'),
      );

      // Set required fields
      request.fields['scale'] = scale.toString();
      request.fields['model'] = model;

      // Optional parameters based on model
      if (useFaceEnhance && (model == 'plus' || model == 'general')) {
        request.fields['fx'] = ''; // Empty string enables face enhancement
        print('Face enhancement enabled');
      }

      if (model == 'diffuser') {
        if (prompt != null && prompt.isNotEmpty) {
          request.fields['prompt'] = prompt;
          print('Using prompt: $prompt');
        }
        if (creativity != null) {
          request.fields['creativity'] = creativity.toString();
          print('Using creativity: $creativity');
        }
      }

      // Set cookie header for client ID (as per API docs)
      request.headers['Cookie'] = 'client_id=${ApiConfig.clientId}';
      if (kIsWeb) {
        request.headers['cookie'] = 'client_id=${ApiConfig.clientId}';
      }

      print('Reading image file...');

      // Handle both File and XFile
      Uint8List? bytes;
      String? filename;

      if (kIsWeb && imageFile is XFile) {
        bytes = await imageFile.readAsBytes();
        filename = imageFile.name.isNotEmpty ? imageFile.name : 'image.jpg';
        print('Read ${bytes.length} bytes from XFile (web)');
      } else if (!kIsWeb && imageFile is File) {
        bytes = await imageFile.readAsBytes();
        filename = imageFile.path.split('/').last;
        print('Read ${bytes.length} bytes from File (mobile)');
      } else if (imageFile is XFile) {
        bytes = await imageFile.readAsBytes();
        filename = imageFile.name.isNotEmpty ? imageFile.name : 'image.jpg';
        print('Read ${bytes.length} bytes from XFile (fallback)');
      } else {
        throw Exception('Unsupported file type: ${imageFile.runtimeType}');
      }

      if (bytes.isEmpty) {
        throw Exception('Failed to read image bytes');
      }

      // Create multipart file from bytes (field name must be 'image' as per API docs)
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: filename,
        ),
      );

      print(
          'Sending request to ${ApiConfig.baseUrl}${ApiConfig.uploadEndpoint}');
      print('Headers: ${request.headers}');
      print('Fields: ${request.fields}');
      print('Files count: ${request.files.length}');

      // Send request with timeout
      http.StreamedResponse response;
      try {
        response = await request.send().timeout(
          ApiConfig.uploadTimeout,
          onTimeout: () {
            throw TimeoutException(
                'Upload request timeout after ${ApiConfig.uploadTimeout.inMinutes} minutes');
          },
        );
      } catch (e) {
        if (e is TimeoutException) {
          print('Upload Error: Request timeout - ${e.message}');
          rethrow;
        } else if (e.toString().contains('Failed to fetch') ||
            e.toString().contains('ClientException')) {
          print('Upload Error: Network error');
          throw Exception(
              'Network error: Failed to connect to API. Please check your internet connection and try again.');
        }
        rethrow;
      }

      final body = await response.stream.bytesToString();

      print('========================================');
      print('UPLOAD API RESPONSE:');
      print('Status Code: ${response.statusCode}');
      print('Client ID Used: ${ApiConfig.clientId}');
      print('Response Headers: ${response.headers}');
      print('Response Body (RAW): $body');
      print('========================================');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✓ Upload successful!');
        return body;
      } else if (response.statusCode == 429) {
        print('✗ API returned 429: Rate limit exceeded');
        String errorMsg =
            'Too many requests. Please wait a moment and try again.';

        try {
          final jsonBody = jsonDecode(body);
          if (jsonBody is Map && jsonBody['error'] != null) {
            errorMsg = jsonBody['error'].toString();
          } else if (jsonBody is Map && jsonBody['message'] != null) {
            errorMsg = jsonBody['message'].toString();
          }
        } catch (e) {
          if (body.isNotEmpty && body.length < 200) {
            errorMsg = 'API Error: $body';
          }
        }

        final retryAfter = response.headers['retry-after'];
        if (retryAfter != null) {
          errorMsg = 'Too many requests. Please wait $retryAfter seconds.';
        }

        throw Exception(errorMsg);
      } else if (response.statusCode == 400) {
        print('✗ Upload failed: Bad request (400)');
        print('Response body: $body');
        print('Request fields: ${request.fields}');
        print('File size: ${bytes.length} bytes');

        // Try to parse error message from response
        String errorMsg =
            'Invalid request. Please check your image and settings.';
        try {
          final jsonBody = jsonDecode(body);
          if (jsonBody is Map && jsonBody['error'] != null) {
            errorMsg = 'Upload failed: ${jsonBody['error']}';
          } else if (jsonBody is Map && jsonBody['message'] != null) {
            errorMsg = 'Upload failed: ${jsonBody['message']}';
          }
        } catch (e) {
          if (body.isNotEmpty && body.length < 300) {
            errorMsg = 'Upload failed: $body';
          }
        }

        throw Exception(errorMsg);
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        print('✗ Upload failed: Authentication error (${response.statusCode})');
        throw Exception(
            'Authentication failed. Please check your API credentials.');
      } else if (response.statusCode >= 500) {
        print('✗ Upload failed: Server error (${response.statusCode}) - $body');
        throw Exception('Server error. Please try again later.');
      } else {
        print('✗ Upload failed with status ${response.statusCode}: $body');
        throw Exception(
            'Upload failed: Server returned status ${response.statusCode}. Please try again.');
      }
    } catch (e, stackTrace) {
      print('Upload Error Details:');
      print('  Error: $e');
      print('  Type: ${e.runtimeType}');
      print('  Stack Trace: $stackTrace');

      String errorMessage = 'Failed to upload image';
      if (e.toString().contains('TimeoutException')) {
        errorMessage =
            'Upload timeout. The image might be too large or server is slow.';
      } else if (e.toString().contains('Network') ||
          e.toString().contains('Failed to fetch')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().contains('Exception')) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }

      throw Exception(errorMessage);
    }
  }

  /// Get account quota information
  /// Returns quota data from API
  static Future<Map<String, dynamic>?> getAccountInfo() async {
    try {
      final headers = <String, String>{
        'Cookie': 'client_id=${ApiConfig.clientId}',
      };

      if (kIsWeb) {
        headers['cookie'] = 'client_id=${ApiConfig.clientId}';
      }

      print(
          'Getting account info - URL: ${ApiConfig.baseUrl}${ApiConfig.accountEndpoint}');

      final res = await http
          .get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.accountEndpoint}'),
        headers: headers,
      )
          .timeout(
        ApiConfig.statusCheckTimeout,
        onTimeout: () {
          throw Exception('Account info request timeout');
        },
      );

      print('========================================');
      print('ACCOUNT INFO API RESPONSE:');
      print('Status Code: ${res.statusCode}');
      print('Client ID Used: ${ApiConfig.clientId}');
      print('Response Body (RAW): ${res.body}');
      print('========================================');

      if (res.statusCode == 200) {
        try {
          final decoded = jsonDecode(res.body);
          print('Decoded account info: $decoded');

          if (decoded is Map<String, dynamic>) {
            return decoded;
          }
          return null;
        } catch (e) {
          print('JSON decode error: $e');
          return null;
        }
      } else {
        print('Account info check failed with status ${res.statusCode}');
        return null;
      }
    } catch (e, stackTrace) {
      print('Account Info Error: $e');
      print('Stack Trace: $stackTrace');
      return null;
    }
  }

  /// Check the status of the upscaling process
  /// Returns a map with the status data containing:
  /// - processed: List of URLs for completed images
  /// - processing: List of images currently being processed
  /// - pending: List of images waiting to be processed
  static Future<Map<String, dynamic>?> checkStatus() async {
    try {
      final headers = <String, String>{
        'Cookie': 'client_id=${ApiConfig.clientId}',
      };

      if (kIsWeb) {
        headers['cookie'] = 'client_id=${ApiConfig.clientId}';
      }

      print(
          'Checking status - URL: ${ApiConfig.baseUrl}${ApiConfig.statusEndpoint}');

      final res = await http
          .get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.statusEndpoint}'),
        headers: headers,
      )
          .timeout(
        ApiConfig.statusCheckTimeout,
        onTimeout: () {
          throw Exception('Status check request timeout');
        },
      );

      print('========================================');
      print('STATUS CHECK API RESPONSE:');
      print('Status Code: ${res.statusCode}');
      print('Client ID Used: ${ApiConfig.clientId}');
      print('Response Body (RAW): ${res.body}');
      print('========================================');

      if (res.statusCode == 200) {
        try {
          final decoded = jsonDecode(res.body);
          print('Decoded status: $decoded');

          if (decoded is Map<String, dynamic>) {
            // API returns: {"processed": [...], "processing": [...], "pending": [...]}
            return decoded;
          } else if (decoded is List) {
            // Fallback if API returns just a list
            return {'processed': decoded};
          } else {
            print('Unexpected response format: ${decoded.runtimeType}');
            return {'raw': decoded.toString()};
          }
        } catch (e) {
          print('JSON decode error: $e');
          return null;
        }
      } else {
        print('Status check failed with status ${res.statusCode}');
        return null;
      }
    } catch (e, stackTrace) {
      print('Status Check Error: $e');
      print('Stack Trace: $stackTrace');
      return null;
    }
  }

  /// Poll status until processed images are available
  /// Returns processed image URLs when ready
  /// Based on API docs polling pattern
  static Future<List<String>?> pollForProcessedImages({
    int maxAttempts = 120, // 2 minutes with 1s delay
    int delaySeconds = 1, // API docs use 1 second
  }) async {
    print(
        'Starting to poll for processed images (max $maxAttempts attempts, ${delaySeconds}s delay)');

    for (int i = 0; i < maxAttempts; i++) {
      print('Poll attempt ${i + 1}/$maxAttempts');

      final data = await checkStatus();

      if (data == null) {
        print('Status check returned null, retrying...');
        await Future.delayed(Duration(seconds: delaySeconds));
        continue;
      }

      print('Status response keys: ${data.keys.toList()}');

      // Check for processed images (as per API docs)
      if (data['processed'] != null) {
        final processed = data['processed'];
        print(
            'Found "processed" field: $processed (type: ${processed.runtimeType})');

        if (processed is List && processed.isNotEmpty) {
          List<String> processedUrls =
              processed.map((e) => e.toString()).toList();
          print(
              '✓ Found ${processedUrls.length} processed image(s): $processedUrls');
          return processedUrls;
        }
      }

      // Check if there are any pending or processing items
      final hasPending = data['pending'] != null &&
          (data['pending'] is List && (data['pending'] as List).isNotEmpty);
      final hasProcessing = data['processing'] != null &&
          (data['processing'] is List &&
              (data['processing'] as List).isNotEmpty);

      if (!hasPending &&
          !hasProcessing &&
          (data['processed'] == null || (data['processed'] as List).isEmpty)) {
        // No items in any queue - something might be wrong
        print(
            '⚠ No items in any queue. Upload might have failed or been rejected.');
        throw Exception(
            'No images found in processing queue. Upload might have failed.');
      }

      print(
          'Waiting ${delaySeconds}s before next poll... (pending: $hasPending, processing: $hasProcessing)');
      await Future.delayed(Duration(seconds: delaySeconds));
    }

    print(
        '✗ Polling timeout: No processed images found after $maxAttempts attempts');
    throw Exception(
        'Processing timeout: The image is taking longer than expected to process. Please try again later.');
  }

  /// Download processed images from URLs
  /// Returns list of downloaded File objects (mobile) or XFile objects (web)
  /// Optionally deletes images after download using ?delete_after_download parameter
  static Future<List<dynamic>> downloadProcessedImages(
    List<String> urls, {
    bool deleteAfterDownload = true, // As per API docs recommendation
  }) async {
    List<dynamic> files = [];

    try {
      for (var url in urls) {
        try {
          print('Downloading image from: $url');

          // Add delete_after_download parameter if requested (as per API docs)
          final uri = deleteAfterDownload
              ? Uri.parse(url)
                  .replace(queryParameters: {'delete_after_download': ''})
              : Uri.parse(url);

          // Can also pass client_id as query param instead of cookie (as per API docs)
          final headers = <String, String>{
            'Cookie': 'client_id=${ApiConfig.clientId}',
          };
          if (kIsWeb) {
            headers['cookie'] = 'client_id=${ApiConfig.clientId}';
          }

          final response = await http.get(uri, headers: headers).timeout(
            ApiConfig.downloadTimeout,
            onTimeout: () {
              throw Exception('Download timeout for $url');
            },
          );

          if (response.statusCode == 200) {
            if (kIsWeb) {
              final fileName = url.split('/').last.split('?').first;
              String mimeType = 'image/png';
              if (fileName.endsWith('.jpg') || fileName.endsWith('.jpeg')) {
                mimeType = 'image/jpeg';
              } else if (fileName.endsWith('.webp')) {
                mimeType = 'image/webp';
              }

              final xFile = XFile.fromData(
                response.bodyBytes,
                mimeType: mimeType,
                name: fileName,
              );
              files.add(xFile);
              print(
                  'Downloaded file: $fileName (${response.bodyBytes.length} bytes)');
            } else {
              final dir = await getApplicationDocumentsDirectory();
              final fileName = url.split('/').last.split('?').first;
              final file = File('${dir.path}/upscaled_$fileName');
              await file.writeAsBytes(response.bodyBytes);
              files.add(file);
              print(
                  'Downloaded file: $fileName (${response.bodyBytes.length} bytes)');
            }
          } else {
            print('Failed to download $url: Status ${response.statusCode}');
          }
        } catch (e, stackTrace) {
          print('Error downloading $url: $e');
          print('Stack Trace: $stackTrace');
        }
      }
    } catch (e) {
      print('Download Error: $e');
    }

    return files;
  }

  /// Complete upscaling workflow: upload, poll, and download
  /// Accepts either File (mobile) or XFile (web/mobile)
  /// Includes retry logic for rate limiting
  /// Checks quota before uploading
  static Future<List<dynamic>?> upscaleImage(
    dynamic imageFile, {
    required String model,
    required int scale,
    bool useFaceEnhance = false,
    String? prompt,
    double? creativity,
    Function(int)? onProgress,
    int maxRetries = 1, // NO RETRIES - Changed from 3 to 1 to save API balance
    bool checkQuota = true,
  }) async {
    // Step 0: Check quota before uploading
    if (checkQuota) {
      print('=== Step 0: Checking quota ===');
      onProgress?.call(5);

      final accountInfo = await getAccountInfo();
      if (accountInfo != null) {
        final quota = accountInfo['quota'];
        final balance = accountInfo['balance'] ?? 0;

        // Parse quota
        double? remaining = 0;
        if (quota != null) {
          if (quota is String) {
            // Format: "0.3 / 0.3"
            final parts = quota.split(' / ');
            if (parts.length == 2) {
              final used = double.tryParse(parts[0]) ?? 0;
              final total = double.tryParse(parts[1]) ?? 0;
              remaining = total - used;
            }
          } else if (quota is Map) {
            final used = (quota['used'] as num?)?.toDouble() ?? 0;
            final total = (quota['total'] as num?)?.toDouble() ?? 0;
            remaining = total - used;
          }
        }

        final hasQuota = remaining > 0 || (balance is num && balance > 0);

        print('Quota Status: ${quota ?? 'N/A'}');
        print('Balance: $balance');
        print('Remaining: $remaining');

        if (!hasQuota) {
          throw Exception(
              'No quota available. Free quota exhausted and balance is 0. Please purchase credits to continue.');
        }

        print('✓ Quota available, proceeding with upload');
      }
    }

    // NO RETRIES - Single attempt only to save API balance
    try {
      // Step 1: Upload image (ONLY ONCE)
      print('=== Step 1: Uploading image (Single attempt - NO RETRIES) ===');
      onProgress?.call(10);

      final uploadResult = await uploadImage(
        imageFile,
        model: model,
        scale: scale,
        useFaceEnhance: useFaceEnhance,
        prompt: prompt,
        creativity: creativity,
      );

      if (uploadResult == null) {
        throw Exception('Upload failed: No response from server');
      }

      print('✓ Upload successful, response: $uploadResult');

      // Small delay to let server start processing
      print('Waiting 2 seconds for server to start processing...');
      await Future.delayed(const Duration(seconds: 2));

      // Step 2: Poll for processed images
      print('=== Step 2: Polling for processed images ===');
      onProgress?.call(30);
      final processedUrls = await pollForProcessedImages(
        maxAttempts: 120, // 2 minutes
        delaySeconds: 1, // As per API docs
      );

      if (processedUrls == null || processedUrls.isEmpty) {
        throw Exception(
            'No processed images found. The server may still be processing. Please try again in a moment.');
      }

      print(
          '✓ Found ${processedUrls.length} processed image(s): $processedUrls');

      // Step 3: Download processed images
      print('=== Step 3: Downloading processed images ===');
      onProgress?.call(80);
      final downloadedFiles = await downloadProcessedImages(
        processedUrls,
        deleteAfterDownload: true, // Clean up server as per API docs
      );

      if (downloadedFiles.isEmpty) {
        throw Exception(
            'Failed to download processed images. Please check the URLs and try again.');
      }

      print('✓ Successfully downloaded ${downloadedFiles.length} file(s)');
      onProgress?.call(100);
      return downloadedFiles;
    } catch (e, stackTrace) {
      // NO RETRIES AT ALL - Just fail and let user try again manually
      print('✗ Upscale Error: $e');
      print('Stack Trace: $stackTrace');
      print('⚠️ NO RETRIES - User must try again manually to save API balance');
      rethrow; // Fail immediately - no retries
    }
  }
}

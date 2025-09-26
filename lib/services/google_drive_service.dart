import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:url_launcher/url_launcher.dart';

class GoogleDriveService {
  // Replace with your Google Drive API credentials
  static const String _clientId = 'YOUR_CLIENT_ID';
  static const String _clientSecret = 'YOUR_CLIENT_SECRET';
  static const List<String> _scopes = [
    drive.DriveApi.driveScope,
  ];
  
  late drive.DriveApi _driveApi;
  bool _isInitialized = false;
  
  Future<void> initialize() async {
    log('initialize function called');
    if (_isInitialized) return;
    log('initialize function if statement');
    final client = await clientViaUserConsent(
      ClientId(_clientId, _clientSecret),
      _scopes,
      (url) async {
        // Handle the URL for user consent
        // You might want to launch the URL for the user to authenticate
        return;
      },
    );
    log('initialize function client');
    
    _driveApi = drive.DriveApi(client);
    _isInitialized = true;
  }
  
  Future<String> uploadFile(File file, String folderName) async {
    log('upload file function called');
    await initialize();
    log('upload file function initialized');
    // Create or get folder
    final folderId = await _getOrCreateFolder(folderName);
    
    // Upload file
    final fileName = path.basename(file.path);
    final fileStream = file.openRead();
    
    final driveFile = drive.File()
      ..name = fileName
      ..parents = [folderId];
    
    final uploadResponse = await _driveApi.files.create(
      driveFile,
      uploadMedia: drive.Media(fileStream, file.lengthSync()),
    );
    
    // Make the file publicly accessible
    await _driveApi.permissions.create(
      drive.Permission(role: 'reader', type: 'anyone'),
      uploadResponse.id!,
    );
    
    // Get the web view link
    final fileDetails = await _driveApi.files.get(
      uploadResponse.id!,
      $fields: 'webViewLink',
    );
    
    return (fileDetails as drive.File).webViewLink ?? '';
  }
  
  Future<String> _getOrCreateFolder(String folderName) async {
    // Search for existing folder
    final searchResponse = await _driveApi.files.list(
      q: "mimeType='application/vnd.google-apps.folder' and name='$folderName' and trashed=false",
      spaces: 'drive',
    );
    
    if (searchResponse.files?.isNotEmpty ?? false) {
      return searchResponse.files!.first.id!;
    }
    
    // Create new folder
    final folder = drive.File()
      ..name = folderName
      ..mimeType = 'application/vnd.google-apps.folder';
    
    final response = await _driveApi.files.create(folder);
    return response.id!;
  }
  
  Future<void> launchFile(String fileUrl) async {
    final uri = Uri.parse(fileUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $fileUrl';
    }
  }
} 
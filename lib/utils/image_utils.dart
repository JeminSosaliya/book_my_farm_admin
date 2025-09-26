String getGoogleDriveImageUrl(String driveUrl) {
  // Handle empty or null URLs
  if (driveUrl.isEmpty) return driveUrl;

  // If it's already in the correct format, return as is
  if (driveUrl.contains('uc?')) return driveUrl;

  // Extract the file ID from various Google Drive URL formats
  String? fileId;

  // Format 1: /file/d/FILE_ID/view
  final fileRegExp = RegExp(r'/file/d/([a-zA-Z0-9_-]+)');
  final fileMatch = fileRegExp.firstMatch(driveUrl);

  // Format 2: /d/FILE_ID/
  final dRegExp = RegExp(r'/d/([a-zA-Z0-9_-]+)');
  final dMatch = dRegExp.firstMatch(driveUrl);

  // Format 3: id=FILE_ID
  final idRegExp = RegExp(r'id=([a-zA-Z0-9_-]+)');
  final idMatch = idRegExp.firstMatch(driveUrl);

  if (fileMatch != null && fileMatch.groupCount >= 1) {
    fileId = fileMatch.group(1);
  } else if (dMatch != null && dMatch.groupCount >= 1) {
    fileId = dMatch.group(1);
  } else if (idMatch != null && idMatch.groupCount >= 1) {
    fileId = idMatch.group(1);
  }

  if (fileId != null) {
    // Return the direct download URL instead of view URL
    return 'https://drive.google.com/uc?id=$fileId';
  }

  // If no file ID found, return original URL
  return driveUrl;
}

String getGoogleDriveImageUrl(String driveUrl) {
  if (driveUrl.isEmpty) return driveUrl;
  if (driveUrl.contains('uc?')) return driveUrl;
  String? fileId;

  final RegExp fileRegExp = RegExp(r'/file/d/([a-zA-Z0-9_-]+)');
  final RegExpMatch? fileMatch = fileRegExp.firstMatch(driveUrl);
  final RegExp dRegExp = RegExp(r'/d/([a-zA-Z0-9_-]+)');
  final RegExpMatch? dMatch = dRegExp.firstMatch(driveUrl);
  final RegExp idRegExp = RegExp(r'id=([a-zA-Z0-9_-]+)');
  final RegExpMatch? idMatch = idRegExp.firstMatch(driveUrl);

  if (fileMatch != null && fileMatch.groupCount >= 1) {
    fileId = fileMatch.group(1);
  } else if (dMatch != null && dMatch.groupCount >= 1) {
    fileId = dMatch.group(1);
  } else if (idMatch != null && idMatch.groupCount >= 1) {
    fileId = idMatch.group(1);
  }

  if (fileId != null) {
    return 'https://drive.google.com/uc?id=$fileId';
  }

  return driveUrl;
}

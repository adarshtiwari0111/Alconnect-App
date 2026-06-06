import 'package:alconnect/models/JobModel.dart';
import 'package:url_launcher/url_launcher.dart';

String mimeTypeFromFileName(String fileName) {
  final ext = fileName.split('.').last.toLowerCase();
  switch (ext) {
    case 'pdf':
      return 'application/pdf';
    case 'doc':
      return 'application/msword';
    case 'docx':
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    default:
      return 'application/octet-stream';
  }
}

Future<bool> openJobDocument(Job job) async {
  final url = job.documentUrl?.trim();
  if (url == null || url.isEmpty) return false;

  return _launchExternalUrl(url);
}

Future<bool> openJobApplyLink(Job job) async {
  final url = job.applyLink?.trim();
  if (url == null || url.isEmpty) return false;

  return _launchExternalUrl(url);
}

Future<bool> _launchExternalUrl(String url) async {
  var uri = Uri.tryParse(url);
  if (uri == null) return false;

  if (!uri.hasScheme) {
    uri = Uri.tryParse('https://$url');
  }
  if (uri == null) return false;

  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

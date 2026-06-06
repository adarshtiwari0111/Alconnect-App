// import 'package:dio/dio.dart' as dio show Response;
// import 'package:alconnect/core/constants/api_constants.dart';
// import '../core/api_client.dart';

// /// Connection/network API wrapper.
// ///
// /// Handles suggestions, requests, user connections, and notification endpoints.
// class ConnectionServices {
//   final ApiService _apiService = ApiService();

//   Future<dio.Response<dynamic>> getSuggestions({
//     int page = 1,
//     int limit = 20,
//     String? search,
//   }) async {
//     return _apiService.get(
//       ApiConstants.urlConntionSuggesion,
//       queryParameters: {
//         'page': page,
//         'limit': limit,
//         if (search != null && search.isNotEmpty) 'search': search,
//       },
//     );
//   }

//   Future<dio.Response<dynamic>> sendRequest(String userId) async {
//     return _apiService.post('${ApiConstants.urlSendRequest}/$userId', {});
//   }

//   Future<dio.Response<dynamic>> getRequests() async {
//     return _apiService.get(ApiConstants.urlGetRecivedRequests);
//   }

//   Future<dio.Response<dynamic>> getSentRequests() async {
//     return _apiService.get(ApiConstants.urlGetSentRequests);
//   }

//   Future<dio.Response<dynamic>> updateRequestStatus(
//     String requestId,
//     String status,
//   ) async {
//     return _apiService.patch('${ApiConstants.urlAcctionOnRequest}/$requestId', {'status': status});

//   }

//   Future<dio.Response<dynamic>> getConnections({String? search}) async {
//     return _apiService.get(
//       ApiConstants.urlGetConnection,
//       queryParameters: {
//         if (search != null && search.isNotEmpty) 'search': search,
//       },
//     );
//   }

//   Future<dio.Response<dynamic>> getNotifications() async {
//     return _apiService.get(ApiConstants.urlNotifications);
//   }

//   Future<dio.Response<dynamic>> getProfileNetwork(String userId) async {
//     return _apiService.get('${ApiConstants.urlGetConnProf}/$userId');
//   }

//   Future<dio.Response<dynamic>> sendProfileRequest(String userId) async {
//     return _apiService.post('${ApiConstants.urlSendRequest}/$userId', {});
//   }
// }

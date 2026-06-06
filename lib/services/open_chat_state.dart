/// Singleton to track the currently open chatId (if any).
class OpenChatState {
  static final OpenChatState _instance = OpenChatState._internal();
  String? _openChatId;

  OpenChatState._internal();

  static OpenChatState get instance => _instance;

  String? get openChatId => _openChatId;

  void setOpenChatId(String? chatId) {
    _openChatId = chatId;
  }
}

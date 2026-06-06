import 'package:flutter/material.dart';

class CommentView {
  const CommentView({
    required this.id,
    required this.author,
    required this.content,
    required this.photoUrl,
    required this.headline,
    required this.isOwn,
  });

  final String id;
  final String author;
  final String content;
  final String photoUrl;
  final String headline;
  final bool isOwn;

  factory CommentView.fromJson(
    Map<String, dynamic> json, {
    String? currentUserId,
    String? currentUserName,
    String? currentUserPhotoUrl,
    String? currentUserHeadline,
  }) {
    // String firstNonEmpty(List<dynamic> values, {String fallback = ''}) {
    //   for (final value in values) {
    //     if (value == null) continue;
    //     final text = value.toString().trim();
    //     if (text.isNotEmpty) return text;
    //   }
    //   return fallback;
    // }

    final rawUserId = json['userId'];
    final authorId =
        rawUserId == null ? '' : rawUserId.toString().trim();

    final authorData = json['author'];
    Map<String, dynamic>? authorMap;
    if (authorData is Map) {
      authorMap = authorData.map(
        (key, value) => MapEntry(key.toString(), value),
      );
    }

    final content = json['content']?.toString() ?? '';

    final authorName = json['user']?['name'] ??
        authorMap?['name']?.toString() ??
        (authorId.isNotEmpty ? 'Anonymous User' : 'User');

    final photoUrl = json['user']?['photoURL'] ??
        authorMap?['photoURL']?.toString() ??
        authorMap?['photoUrl']?.toString() ??
        (authorId.isNotEmpty &&
                currentUserId != null &&
                currentUserId == authorId
            ? currentUserPhotoUrl ?? ''
            : '');

    final headline = (authorId.isNotEmpty &&
            currentUserId != null &&
            currentUserId == authorId)
        ? (currentUserHeadline ?? '')
        : (json['user']?['headline'] ??
            authorMap?['headline']?.toString() ??
            '');

    final id = json['id']?.toString() ?? '';

    final resolvedCurrentUserId = currentUserId?.trim() ?? '';

    return CommentView(
      id: id,
      author: authorName,
      content: content,
      photoUrl: photoUrl,
      headline: headline,
      isOwn: resolvedCurrentUserId.isNotEmpty && authorId == resolvedCurrentUserId,
    );
  }

  CommentView copyWith({
    String? id,
    String? author,
    String? content,
    String? photoUrl,
    String? headline,
    bool? isOwn,
  }) {
    return CommentView(
      id: id ?? this.id,
      author: author ?? this.author,
      content: content ?? this.content,
      photoUrl: photoUrl ?? this.photoUrl,
      headline: headline ?? this.headline,
      isOwn: isOwn ?? this.isOwn,
    );
  }
}

class PostCommentSheetProvider extends ChangeNotifier {
  PostCommentSheetProvider({
    required Future<bool> Function(String comment) onSubmit,
    required Future<List<Map<String, dynamic>>> Function() loadComments,
    required Future<bool> Function(String commentId, String updatedComment)
        onUpdateComment,
    required Future<bool> Function(String commentId) onDeleteComment,
    String? currentUserId,
    String? currentUserName,
    String? currentUserPhotoUrl,
    String? currentUserHeadline,
  })  : _onSubmit = onSubmit,
        _loadComments = loadComments,
        _onUpdateComment = onUpdateComment,
        _onDeleteComment = onDeleteComment,
        _currentUserId = currentUserId,
        _currentUserName = currentUserName,
        _currentUserPhotoUrl = currentUserPhotoUrl,
        _currentUserHeadline = currentUserHeadline;

  final Future<bool> Function(String comment) _onSubmit;
  final Future<List<Map<String, dynamic>>> Function() _loadComments;
  final Future<bool> Function(String commentId, String updatedComment)
      _onUpdateComment;
  final Future<bool> Function(String commentId) _onDeleteComment;
  final String? _currentUserId;
  final String? _currentUserName;
  final String? _currentUserPhotoUrl;
  final String? _currentUserHeadline;

  final TextEditingController commentController = TextEditingController();

  bool _isSubmitting = false;
  bool _isLoadingComments = true;
  List<CommentView> _comments = const [];

  bool get isSubmitting => _isSubmitting;
  bool get isLoadingComments => _isLoadingComments;
  List<CommentView> get comments => _comments;

  Future<void> initialize() async {
    await loadComments();
  }

  Future<void> loadComments() async {
    _isLoadingComments = true;
    notifyListeners();

    final rawComments = await _loadComments();
    _comments = rawComments
        .map(
          (item) => CommentView.fromJson(
            item,
            currentUserId: _currentUserId,
            currentUserName: _currentUserName,
            currentUserPhotoUrl: _currentUserPhotoUrl,
            currentUserHeadline: _currentUserHeadline,
          ),
        )
        .toList();
    _isLoadingComments = false;
    notifyListeners();
  }

  Future<bool> submitComment() async {
    final comment = commentController.text.trim();
    if (comment.isEmpty || _isSubmitting) {
      return false;
    }

    _isSubmitting = true;
    notifyListeners();

    var isSuccess = false;
    try {
      isSuccess = await _onSubmit(comment);
    } catch (_) {
      isSuccess = false;
    }

    _isSubmitting = false;

    if (isSuccess) {
      commentController.clear();
      
      // Construct display name with fallbacks
      String getDisplayName() {
        if (_currentUserName != null && _currentUserName.trim().isNotEmpty) {
          return _currentUserName.trim();
        }
        return 'You';
      }
      
      _comments = [
        CommentView(
          id: 'local-${DateTime.now().millisecondsSinceEpoch}',
          author: getDisplayName(),
          content: comment,
          photoUrl: _currentUserPhotoUrl ?? '',
          headline: _currentUserHeadline ?? '',
          isOwn: true,
        ),
        ..._comments,
      ];
    }

    notifyListeners();
    return isSuccess;
  }

  Future<bool> updateComment(CommentView item, String updatedText) async {
    if (updatedText.isEmpty || updatedText == item.content) {
      return false;
    }

    final isSuccess = await _onUpdateComment(item.id, updatedText);
    if (!isSuccess) {
      return false;
    }

    _comments = _comments
        .map(
          (comment) => comment.id == item.id
              ? comment.copyWith(content: updatedText)
              : comment,
        )
        .toList();
    notifyListeners();
    return true;
  }

  Future<bool> deleteComment(CommentView item) async {
    final isSuccess = await _onDeleteComment(item.id);
    if (!isSuccess) {
      return false;
    }

    _comments = _comments.where((comment) => comment.id != item.id).toList();
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }
}
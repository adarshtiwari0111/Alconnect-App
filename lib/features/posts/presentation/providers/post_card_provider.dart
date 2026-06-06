import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';
import 'package:alconnect/models/post/post_model.dart';
import 'package:flutter/foundation.dart';

class PostCardProvider extends ChangeNotifier {
  PostCardProvider({required PostModel post})
      : _post = post,
        _selectedReaction = post.currentUserReaction;

  PostModel _post;
  String? _selectedReaction;

  PostModel get post => _post;
  String? get selectedReaction => _selectedReaction;

  int _safeDecrement(int value) => value > 0 ? value - 1 : 0;

  void _applyLocalReaction(String reactionType) {
    final previousReaction = _selectedReaction;

    var likes = _post.likes;
    var loves = _post.loves;
    var claps = _post.claps;

    if (previousReaction == reactionType) {
      if (reactionType == 'like') likes = _safeDecrement(likes);
      if (reactionType == 'love') loves = _safeDecrement(loves);
      if (reactionType == 'clap') claps = _safeDecrement(claps);
      _selectedReaction = null;
    } else {
      if (previousReaction == 'like') likes = _safeDecrement(likes);
      if (previousReaction == 'love') loves = _safeDecrement(loves);
      if (previousReaction == 'clap') claps = _safeDecrement(claps);

      if (reactionType == 'like') likes += 1;
      if (reactionType == 'love') loves += 1;
      if (reactionType == 'clap') claps += 1;
      _selectedReaction = reactionType;
    }

    _post = _post.copyWith(
      likes: likes,
      loves: loves,
      claps: claps,
    );
  }

  Future<bool> reactToPost({
    required String reactionType,
    required PostController controller,
  }) async {
    if (_post.id <= 0) {
      return false;
    }

    final previousPost = _post;
    final previousReaction = _selectedReaction;
    final shouldRemove = previousReaction == reactionType;

    _applyLocalReaction(reactionType);
    notifyListeners();

    final isSuccess = await controller.reactToPost(
      postId: _post.id,
      reactionType: reactionType,
      remove: shouldRemove,
    );

    if (!isSuccess) {
      _post = previousPost;
      _selectedReaction = previousReaction;
      notifyListeners();
    }

    return isSuccess;
  }

  void updateCommentCount(int totalComments) {
    _post = _post.copyWith(totalComments: totalComments);
    notifyListeners();
  }

  void decrementCommentCount() {
    _post = _post.copyWith(
      totalComments: _post.totalComments > 0 ? _post.totalComments - 1 : 0,
    );
    notifyListeners();
  }
}
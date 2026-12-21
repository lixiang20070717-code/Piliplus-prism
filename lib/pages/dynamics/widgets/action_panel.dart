import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/pages/dynamics_repost/view.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/request_utils.dart';
import 'package:material_ui/material_ui.dart';

class ActionPanel extends StatelessWidget {
  const ActionPanel({
    super.key,
    required this.item,
  });
  final DynamicItemModel item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurfaceVariant;
    final moduleStat = item.modules.moduleStat!;
    final forward = moduleStat.forward!;
    final comment = moduleStat.comment!;
    final like = moduleStat.like!;
    final btnStyle = TextButton.styleFrom(
      tapTargetSize: .padded,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(0, 44),
      foregroundColor: muted,
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Expanded(
            child: Builder(
              builder: (context) {
                return TextButton.icon(
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => RepostPanel(
                      item: item,
                      onSuccess: () {
                        int count = forward.count ?? 0;
                        forward.count = count + 1;
                        if (context.mounted) {
                          (context as Element?)?.markNeedsBuild();
                        }
                      },
                      replyInfo: item.basic?.replyInfo,
                      mentionItem: item.modules.moduleAuthor?.mentionItem,
                    ),
                  ),
                  icon: Icon(
                    Icons.ios_share_rounded,
                    size: 18,
                    color: muted,
                    semanticLabel: "转发",
                  ),
                  style: btnStyle,
                  label: Text(
                    forward.count != null
                        ? NumUtils.numFormat(forward.count)
                        : '转发',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: TextButton.icon(
              onPressed: () => PageUtils.pushDynDetail(
                item,
                isPush: true,
                viewComment: true,
              ),
              icon: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 18,
                color: muted,
                semanticLabel: "评论",
              ),
              style: btnStyle,
              label: Text(
                comment.count != null
                    ? NumUtils.numFormat(comment.count)
                    : '评论',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                final IconData icon;
                final Color color;
                final String label;
                if (like.status ?? false) {
                  icon = Icons.thumb_up_rounded;
                  color = primary;
                  label = '已赞';
                } else {
                  icon = Icons.thumb_up_outlined;
                  color = muted;
                  label = '点赞';
                }
                final likeIcon = Icon(
                  icon,
                  size: 18,
                  color: color,
                  semanticLabel: label,
                );
                return TextButton.icon(
                  onPressed: () => RequestUtils.onLikeDynamic(
                    item,
                    likeIcon.color == primary,
                    () {
                      if (context.mounted) {
                        (context as Element?)?.markNeedsBuild();
                      }
                    },
                  ),
                  icon: likeIcon,
                  style: btnStyle,
                  label: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Text(
                      like.count != null
                          ? NumUtils.numFormat(like.count)
                          : '点赞',
                      key: ValueKey<int?>(like.count),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: like.status! ? primary : muted,
                        fontWeight: (like.status ?? false)
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:than_reader/ui/build_context_x.dart';
import 'package:than_reader/ui/components/scrollable_columm.dart';
import 'package:than_reader/ui/components/t_list_tile.dart';
import 'package:than_reader/ui/components/t_text.dart';

class ShareHomeMenuProps {
  final VoidCallback onCopyAddress;

  const new({required this.onCopyAddress});
}

class ShareHomeMenu extends StatefulWidget {
  const new({super.key, required this.props});
  final ShareHomeMenuProps props;

  @override
  State<ShareHomeMenu> createState() => _ShareHomeMenuState();

  static Future<void> show(
    BuildContext context, {
    required ShareHomeMenuProps props,
  }) {
    return showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => ShareHomeMenu(props: props),
    );
  }
}

class _ShareHomeMenuState extends State<ShareHomeMenu> {
  @override
  Widget build(BuildContext context) {
    return ScrollableColumn(
      children: [
        TListTile.colorSchemeStyle(
          context,
          title: TText.heading('Copy Address'),
          onTap: () {
            context.pop();
            widget.props.onCopyAddress();
          },
        ),

        SizedBox(height: 50),
      ],
    );
  }
}

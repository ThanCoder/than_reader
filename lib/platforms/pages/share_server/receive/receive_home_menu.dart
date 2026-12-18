import 'package:material_ui/material_ui.dart';
import 'package:than_reader/ui/build_context_x.dart';
import 'package:than_reader/ui/components/scrollable_columm.dart';
import 'package:than_reader/ui/components/t_list_tile.dart';
import 'package:than_reader/ui/components/t_text.dart';

class ReceiveHomeMenuProps {
  final VoidCallback onCopyAddress;

  const new({required this.onCopyAddress});
}

class ReceiveHomeMenu extends StatefulWidget {
  const new({super.key, required this.props});
  final ReceiveHomeMenuProps props;

  @override
  State<ReceiveHomeMenu> createState() => _ReceiveHomeMenuState();

  static Future<void> show(
    BuildContext context, {
    required ReceiveHomeMenuProps props,
  }) {
    return showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => ReceiveHomeMenu(props: props),
    );
  }
}

class _ReceiveHomeMenuState extends State<ReceiveHomeMenu> {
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

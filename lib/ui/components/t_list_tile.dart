import 'package:material_ui/material_ui.dart';

import '../build_context_x.dart';

part 't_list_tile_props.dart';

class TListTile extends StatelessWidget {
  const new({
    super.key,
    required this.title,
    this.props = const .new(),
    this.subtitle,
    this.onTap,
  });
  final Widget title;
  final TListTileProps props;
  final Widget? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      leading: props.leading,
      trailing: props.trailing,
      onFocusChange: props.onFocusChange,
      onLongPress: props.onLongPress,
      tileColor: props.tileColor,
      shape: props.shape,
      isThreeLine: props.isThreeLine,
      dense: props.dense,
      visualDensity: props.visualDensity,
      style: props.style,
      selectedColor: props.selectedColor,
      iconColor: props.iconColor,
      textColor: props.textColor,
      titleTextStyle: props.titleTextStyle,
      subtitleTextStyle: props.subtitleTextStyle,
      leadingAndTrailingTextStyle: props.leadingAndTrailingTextStyle,
      contentPadding: props.contentPadding,
      enabled: props.enabled,
      mouseCursor: props.mouseCursor,
      selected: props.selected,
      focusColor: props.focusColor,
      hoverColor: props.hoverColor,
      splashColor: props.splashColor,
      focusNode: props.focusNode,
      autofocus: props.autofocus,
      selectedTileColor: props.selectedTileColor,
      enableFeedback: props.enableFeedback,
      horizontalTitleGap: props.horizontalTitleGap,
      minVerticalPadding: props.minVerticalPadding,
      minLeadingWidth: props.minLeadingWidth,
      minTileHeight: props.minTileHeight,
      titleAlignment: props.titleAlignment,
      internalAddSemanticForOnTap: props.internalAddSemanticForOnTap,
      statesController: props.statesController,
    );
  }

  static TListTile colorSchemeStyle(
    BuildContext context, {
    required Widget title,
    TListTileProps props = const .new(),
    Widget? subtitle,
    VoidCallback? onTap,
  }) {
    return TListTile(
      title: title,
      props: props.copyWith(
        tileColor: context.colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: .circular(14)),
      ),
      subtitle: subtitle,
      onTap: onTap,
    );
  }

  static TListTile colorSchemeErrorStyle(
    BuildContext context, {
    required Widget title,
    TListTileProps props = const .new(),
    Widget? subtitle,
    VoidCallback? onTap,
  }) {
    return TListTile(
      title: title,
      props: props.copyWith(
        tileColor: context.colorScheme.errorContainer,
        shape: RoundedRectangleBorder(borderRadius: .circular(14)),
      ),
      subtitle: subtitle,
      onTap: onTap,
    );
  }
}

import 'package:flutter/widgets.dart';

part 't_text_props.dart';

class TText extends StatelessWidget {
  const new(this.text, {super.key, this.props = const .new()});
  final String text;
  final TTextProps props;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: props.style,
      strutStyle: props.strutStyle,
      textAlign: props.textAlign,
      textDirection: props.textDirection,
      locale: props.locale,
      softWrap: props.softWrap,
      overflow: props.overflow,
      textScaler: props.textScaler,
      maxLines: props.maxLines,
      semanticsLabel: props.semanticsLabel,
      semanticsIdentifier: props.semanticsIdentifier,
      textWidthBasis: props.textWidthBasis,
      textHeightBehavior: props.textHeightBehavior,
      hyphens: props.hyphens,
      selectionColor: props.selectionColor,
    );
  }

  factory TText.heading(String text, {TTextProps props = const .new()}) {
    var style = TextStyle(fontSize: 16, fontWeight: .w600);
    return .new(text, props: props.copyWith(style: props.style ?? style));
  }

  factory TText.small(String text, {TTextProps props = const .new()}) {
    var style = TextStyle(fontSize: 12, fontWeight: .w300);
    return .new(text, props: props.copyWith(style: props.style ?? style));
  }
}

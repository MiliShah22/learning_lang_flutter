import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: TextStyle(
            color: p.ink,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: -.4,
          ),
        ),
        if (trailing != null)
          Text(trailing!, style: TextStyle(color: p.muted, fontSize: 11)),
      ],
    );
  }
}

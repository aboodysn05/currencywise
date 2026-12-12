import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';

// Figma artwork is bundled as PNGs so no SVG package is needed.
class DesignIcon extends StatelessWidget {
  const DesignIcon(this.icon, {super.key, this.size, this.color});
  final IconData icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final asset = designIconAssets[icon];
    if (asset == null) return Icon(icon, size: size, color: color);
    final theme = IconTheme.of(context);
    return ExcludeSemantics(
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Image.asset(
          asset,
          width: size ?? theme.size ?? AppSizes.sectionGap,
          height: size ?? theme.size ?? AppSizes.sectionGap,
          color: color ?? theme.color,
        ),
      ),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class ShareImage extends StatelessWidget {
  const new({super.key, required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: .circular(20),
      child: CachedNetworkImage(
        imageUrl: url,
        fit: .cover,
        progressIndicatorBuilder: (context, url, downloadProgress) => Center(
          child: CircularProgressIndicator(value: downloadProgress.progress),
        ),
        errorWidget: (context, url, error) =>
            Icon(Icons.image_not_supported_outlined, size: 50),
      ),
    );
  }
}

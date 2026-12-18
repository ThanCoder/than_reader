import 'package:material_ui/material_ui.dart';
import 'package:t_client/t_client.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_file.dart';
import 'package:than_reader/ui/build_context_x.dart';

class NovelDownloaderDialog extends StatefulWidget {
  const new({
    super.key,
    required this.hostUr,
    required this.file,
    required this.outPath,
  });
  final String hostUr;
  final NovelFile file;
  final String outPath;

  @override
  State<NovelDownloaderDialog> createState() => _NovelDownloaderDialogState();

  static Future<void> show(
    BuildContext context, {
    required String hostUr,
    required NovelFile file,
    required String outPath,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          NovelDownloaderDialog(hostUr: hostUr, file: file, outPath: outPath),
    );
  }
}

class _NovelDownloaderDialogState extends State<NovelDownloaderDialog> {
  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  void dispose() {
    client.close();
    super.dispose();
  }

  final client = TClient();
  bool isLoading = false;
  double? progress;
  String? error;

  void init() async {
    setState(() {
      progress = null;
      error = null;
    });
    final url = '${widget.hostUr}/api/novel-download/${widget.file.id}';
    final res = await client.downloadProgress(
      url,
      widget.outPath,
      onProgress: (total, loaded) {
        if (!mounted) return;
        setState(() {
          progress = (loaded / total);
        });
      },
    );
    if (!mounted) return;
    if (res.isErr) {
      setState(() {
        error = res.unwrapError();
      });
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final col = Theme.of(context).colorScheme;

    return AlertDialog.adaptive(
      scrollable: true,
      content: Center(
        child: error != null
            ? Text('Erro: $error', style: TextStyle(color: Colors.red))
            : Column(
                spacing: 10,
                mainAxisAlignment: .center,
                crossAxisAlignment: .start,
                children: [
                  Text(
                    '${widget.file.name}: ${(progress ?? 0) < 1 ? 'Downloading' : 'Downloaded'}...',
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(fontWeight: .w600, color: col.onSurface),
                  ),
                  LinearProgressIndicator(value: progress),
                  if (progress != null)
                    Text(
                      '${((progress ?? 0) * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontWeight: .w800,
                        color: col.onSurfaceVariant,
                      ),
                    ),
                  Text(
                    'Saved: ${widget.outPath}',
                    style: TextStyle(
                      fontWeight: .w300,
                      color: col.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        FilledButton(
          onPressed: () {
            context.pop();
          },
          child: Text('Close'),
        ),
      ],
    );
  }
}

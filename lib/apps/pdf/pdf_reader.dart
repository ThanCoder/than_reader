import 'dart:async';
import 'dart:io';

import 'package:cfb_store/cfb_store.dart';
import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';
import 'package:than_pkg_android/than_pkg_android.dart';
import 'package:than_pkg_linux/than_pkg_linux.dart';
import 'package:than_reader/apps/pdf/config_widget/pdf_config_menu.dart';
import 'package:than_reader/apps/pdf/pdf_reader_bookmark_drawer.dart';
import 'package:than_reader/apps/pdf/reader_theme_mode.dart';
import 'package:than_reader/core/models/reader_file.dart';
import 'package:than_reader/core/reader_config/pdf_config.dart';
import 'package:than_reader/ui/build_context_x.dart';
import 'package:than_reader/ui/dialog/snack_alert.dart';

class PdfReader extends StatefulWidget {
  const PdfReader({super.key, required this.file, required this.config});

  final ReaderFile file;
  final PdfConfig config;

  @override
  State<PdfReader> createState() => _PdfReaderState();

  static final cf = CFBStore();
  static const String darkModeEnableKey = 'darkModeEnableKey';
  static const String fullscreenEnableKey = 'fullscreenEnableKey';
  static const String zoomInEnableKey = 'zoomInEnableKey';
  static const String zoomOutEnableKey = 'zoomOutEnableKey';
  static const String zoomLableEnableKey = 'zoomLableEnableKey';
  static const String scrollbarEnableKey = 'scrollbarEnableKey';
  static const String cacheLableEnableKey = 'cacheLableEnableKey';
  static const String maxCountKey = 'maxCountKey';
  static const String maxSizeBytesKey = 'maxSizeBytesKey';

  static bool isEnable(String key) {
    return cf.getBool(key, true);
  }

  static void put(String key, bool value) {
    cf.put(key, value);
  }
}

class _PdfReaderState extends State<PdfReader> {
  final controller = TPdfController();
  late PdfConfig config;
  StreamSubscription? readerAttachSub;
  StreamSubscription? pdfStreamSub;
  StreamSubscription? configStreamSub;
  final cf = PdfReader.cf;

  @override
  void initState() {
    final st = Stopwatch();
    st.start();

    config = widget.config;

    super.initState();
    if (Platform.isAndroid) {
      ThanPkgAndroid.instance.flutterUtils.toggleFullscreen(true);
    }
    controller.attached.listen((_) {
      changedConfig();

      pdfStreamSub = controller.stream.initalized.listen((_) {
        st.stop();
        if (mounted) {
          String msg = '${st.elapsedMilliseconds} ms';
          if (st.elapsed.inSeconds > 0) {
            msg = '${st.elapsed.inSeconds} Seconds';
          }
          showSnackbar(context, 'Loaded: $msg');
        }
        init();
      });
      if (!mounted) return;
      setState(() {});
    });
    configStreamSub = cf.stream.put.listen((event) {
      if (event.key == PdfReader.maxCountKey) {
        // final maxCount = cf.getInt(PdfReader.maxCountKey, 200);
        // controller.action.setPageImageCache(maxCount: maxCount);
      }
      if (event.key == PdfReader.maxSizeBytesKey) {
        // final maxSizeBytes = cf.getInt(
        //   PdfReader.maxSizeBytesKey,
        //   10 * 1024 * 1024,
        // );
        // controller.action.setPageImageCache(maxSizeBytes: maxSizeBytes);
      }
    });
  }

  @override
  void dispose() {
    readerAttachSub?.cancel();
    pdfStreamSub?.cancel();
    configStreamSub?.cancel();
    controller.dispose();
    if (Platform.isAndroid) {
      ThanPkgAndroid.instance.flutterUtils.toggleFullscreen(false);
    }
    super.dispose();
  }

  void changedConfig() {
    if (Platform.isAndroid) {
      ThanPkgAndroid.instance.orientationHandler.setOrientation(
        config.orientation.toMode,
      );
      ThanPkgAndroid.instance.osHandler.keepScreenOn(config.isKeepScreen);
    }
    if (Platform.isLinux) {
      ThanPkgLinux.instance.window.setFullscreen(config.isFullscreen);
    }
    controller.action.addEvent(
      .setScrollbarConfig(
        controller.state.scrollbarConfig.copyWith(
          enable: config.scrollbarEnable,
        ),
      ),
    );
  }

  bool isReady = false;
  void init() {
    // controller.action.setPageImageCache();
    if (config.zoom != 1) {
      // controller.action.setZoom(config.zoom);
      controller.action.addEvent(.setZoom(config.zoom));
    } else {
      controller.action.addEvent(.fitZoom());
    }
    if (config.page != 1) {
      controller.action.addEvent(.jumpPage(config.page));
    }
    // controller.action.setPreloadPageCount(config.preloadPageCount);
    // controller.action.setRenderImageType(config.renderImageType);
    setState(() {
      isReady = true;
    });
  }

  void existsFullscreen() {
    if (config.isFullscreen == false) return;
    if (Platform.isLinux) {
      ThanPkgLinux.instance.window.setFullscreen(false);
    }
    config = config.copyWith(isFullscreen: false);
    setState(() {});
  }

  void toggleFullscreen() {
    config = config.copyWith(isFullscreen: !config.isFullscreen);
    if (Platform.isLinux) {
      ThanPkgLinux.instance.window.setFullscreen(config.isFullscreen);
    }

    setState(() {});
  }

  ThemeData get currentTheme {
    if (config.readerThemeMode == .light) return .light();
    if (config.readerThemeMode == .dark) return .dark();

    return context.isDarkMode ? .dark() : .light();
  }

  bool get isDarkMode {
    return currentTheme == .dark() ? true : false;
  }

  void saveConfig() async {
    final state = controller.state;
    final newCof = config.copyWith(
      page: state.currentPage,
      totalPage: state.totalPage,
      offsetX: state.offsetX,
      scrollbarEnable: state.scrollbarConfig.enable,
      zoom: state.zoom,
      preloadPageCount: state.showVisiblePagesPreloadCount,
      // renderImageType: state.renderImageType,
      type: config.type == .unknown ? .pdf : null,
    );
    await PdfReader.cf.writeAll();

    if (Platform.isAndroid) {
      ThanPkgAndroid.instance.orientationHandler.setOrientation(
        .SCREEN_ORIENTATION_PORTRAIT,
      );
      ThanPkgAndroid.instance.osHandler.keepScreenOn(false);
    }
    if (Platform.isLinux) {
      ThanPkgLinux.instance.window.setFullscreen(false);
    }
    if (!mounted) return;
    Navigator.pop<PdfConfig>(context, newCof);
  }

  void showMenu() async {
    final res = await showModalBottomSheet<PdfConfig>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: 180,
            maxHeight: MediaQuery.of(context).size.height * .8,
          ),
          child: PdfConfigMenu(config: config),
        ),
      ),
    );
    if (res != null) {
      config = res;
      // controller.action.scrollbarEnable(res.scrollbarEnable);
      controller.action.addEvent(
        .setScrollbarConfig(
          controller.state.scrollbarConfig.copyWith(
            enable: res.scrollbarEnable,
          ),
        ),
      );
      setState(() {});
      changedConfig();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: existsFullscreen,
      onLongPress: showMenu,
      onSecondaryTap: showMenu,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          saveConfig();
        },
        child: Theme(
          data: currentTheme,
          child: Builder(
            builder: (context) {
              final col = Theme.of(context).colorScheme;
              return _body(col);
            },
          ),
        ),
      ),
    );
  }

  Scaffold _body(ColorScheme col) {
    return Scaffold(
      backgroundColor: col.surface,
      appBar: config.isFullscreen
          ? null
          : AppBar(
              title: Text(
                widget.file.name.getName(),
                style: TextStyle(fontSize: 15, fontWeight: .w700),
              ),
              backgroundColor: col.surface,
              foregroundColor: col.onSurface,
            ),
      endDrawer: !controller.isAttached
          ? null
          : StreamBuilder(
              stream: controller.stream.pageChanged,
              builder: (context, asyncSnapshot) {
                return PdfReaderBookmarkDrawer(
                  config: config,
                  currentPage: controller.state.currentPage,
                  onClicked: (page) {
                    controller.action.addEvent(.jumpPage(page));
                  },
                );
              },
            ),
      body: Stack(
        children: [
          Positioned.fill(
            top: config.isFullscreen ? 0 : 60,
            left: 0,
            right: 0,
            child: _pdfReader(),
          ),
          if (!config.isFullscreen)
            if (controller.isAttached)
              Positioned(top: 0, left: 0, right: 0, child: _header(col)),
        ],
      ),
    );
  }

  Widget _pdfReader() {
    BlendMode blendMode = .dstIn;
    if (isReady) {
      blendMode = isDarkMode ? .difference : .dstIn;
    }
    return ClipRRect(
      child: ColorFiltered(
        colorFilter: .mode(Colors.white, blendMode),
        child: TPdfReader.file(
          File(widget.file.path),
          controller: controller,
          uiBuilder: .new(
            widgetBuilder: .new(
              footerBuilder: (context, pageItem) => Container(
                width: pageItem.width,
                color: Colors.white,
                child: Center(
                  child: Text(
                    'Page: ${pageItem.pageIndex + 1}',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ),
            eventBuilder: .new(
              onKeyEventAfterConfig: (node, event) {
                if (event is KeyDownEvent) {
                  if (event.physicalKey == .keyF) {
                    toggleFullscreen();
                    return .handled;
                  }
                  if (event.physicalKey == .escape) {
                    existsFullscreen();
                    return .handled;
                  }
                  // print(event.physicalKey);
                  if (event.physicalKey == .minus) {
                    // controller.action.zoomOut();
                    controller.action.addEvent(.zoomOut());
                    return .handled;
                  }
                  if (event.physicalKey == .equal) {
                    // controller.action.zoomIn();
                    controller.action.addEvent(.zoomIn());
                    return .handled;
                  }
                }
                return .ignored;
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(ColorScheme col) {
    return StreamBuilder(
      stream: cf.stream.put,
      builder: (context, asyncSnapshot) {
        return SingleChildScrollView(
          scrollDirection: .horizontal,
          child: Padding(
            padding: .all(8),
            child: Row(
              spacing: 8,
              children: [
                SizedBox(width: 2),
                PdfPageListener(controller: controller),
                SizedBox(width: 2),
                // dark mode
                if (PdfReader.isEnable(PdfReader.darkModeEnableKey))
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: col.surfaceContainerHigh,
                      foregroundColor: col.onSurface,
                    ),
                    onPressed: () {
                      ReaderThemeMode? newMode;
                      if (config.readerThemeMode == .light) {
                        newMode = .dark;
                      } else if (config.readerThemeMode == .dark) {
                        newMode = .light;
                      } else {
                        newMode = .dark;
                      }
                      config = config.copyWith(readerThemeMode: newMode);
                      setState(() {});
                    },
                    icon: Icon(
                      isDarkMode
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                    ),
                  ),
                // fullscreen
                if (PdfReader.isEnable(PdfReader.fullscreenEnableKey))
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: col.surfaceContainerHigh,
                      foregroundColor: col.onSurface,
                    ),
                    onPressed: toggleFullscreen,
                    icon: Icon(Icons.fullscreen),
                  ),
                if (PdfReader.isEnable(PdfReader.zoomOutEnableKey))
                  // zoom out
                  PdfZoomOut(controller: controller),
                if (PdfReader.isEnable(PdfReader.zoomInEnableKey))
                  // zoom int
                  PdfZoomIn(controller: controller),
                // if (PdfReader.isEnable(PdfReader.zoomLableEnableKey))
                //   PdfZoomIn(controller: controller),

                if (PdfReader.isEnable(PdfReader.scrollbarEnableKey))
                  PdfScrollbarToggler(controller: controller),

                PdfLowCacheImageListener(controller: controller),
                PdfHighCacheImageListener(controller: controller),
                // if (PdfReader.isEnable(PdfReader.cacheLableEnableKey))
                // PdfCacheImageListener(controller: controller),
                // PdfRenderImageTypeView(controller: controller),
                // PreloadPageView(controller: controller),
                PdfVisiableCachedPageView(controller: controller),
                // PdfThreadLabelView(controller: controller),
              ],
            ),
          ),
        );
      },
    );
  }
}

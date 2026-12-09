import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/enums.dart';
import '../data/extensions/context_extension.dart';
import '../helper/app_controller.dart';
import 'actions/file_ui_actions.dart';
import 'components/appbar.dart';
import 'components/quick_access/quick_access.dart';
import 'directory_page.dart';
import 'homepage.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});
  static final AppController _controller = AppController();

  @override
  Widget build(BuildContext context) {
    final LayoutType viewType = context.layoutType;

    return ValueListenableBuilder<Directory?>(
      valueListenable: _controller.currentDirectory,
      builder: (context, directory, _) {
        return CallbackShortcuts(
          bindings: _buildShortcuts(context, directory),
          child: Focus(
            autofocus: true,
            child: PopScope(
              canPop: directory == null && !_controller.isSelectionMode,
              onPopInvokedWithResult: (didPop, _) async {
                if (didPop) return;
                if (_controller.isSelectionMode) {
                  _controller.clearSelection();
                } else if (directory != null) {
                  await _controller.goBack();
                }
              },
              child: Scaffold(
                appBar: ToolBar(directory: directory),
                body: Row(
                  children: [
                    if (viewType != LayoutType.mobile) const QuickAccess(),
                    Expanded(
                      child: directory == null
                          ? const HomePage()
                          : DirectoryPage(dir: directory),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Map<ShortcutActivator, VoidCallback> _buildShortcuts(
    BuildContext context,
    Directory? directory,
  ) {
    final bool isMac = Platform.isMacOS;
    return {
      const SingleActivator(LogicalKeyboardKey.f5): () {
        _controller.refreshCurrentDirectory();
      },
      const SingleActivator(LogicalKeyboardKey.escape): () {
        if (_controller.isSelectionMode) {
          _controller.clearSelection();
        } else if (_controller.isSearchOpen.value) {
          _controller.toggleSearch();
        }
      },
      const SingleActivator(LogicalKeyboardKey.backspace): () {
        if (directory != null && !_controller.isSearchOpen.value) {
          _controller.navigateUp();
        }
      },
      const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): () {
        _controller.goBack();
      },
      const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): () {
        _controller.goForward();
      },
      SingleActivator(
        LogicalKeyboardKey.keyA,
        control: !isMac,
        meta: isMac,
      ): () {
        if (directory != null && !_controller.isSearchOpen.value) {
          _controller.selectAll();
        }
      },
      SingleActivator(
        LogicalKeyboardKey.keyC,
        control: !isMac,
        meta: isMac,
      ): () {
        if (_controller.isSelectionMode) {
          final count = _controller.selectedCount;
          _controller.copySelected();
          FileUiActions.showMessage(context, 'Copied $count item(s)');
        }
      },
      SingleActivator(
        LogicalKeyboardKey.keyX,
        control: !isMac,
        meta: isMac,
      ): () {
        if (_controller.isSelectionMode) {
          final count = _controller.selectedCount;
          _controller.cutSelected();
          FileUiActions.showMessage(context, 'Cut $count item(s)');
        }
      },
      SingleActivator(
        LogicalKeyboardKey.keyV,
        control: !isMac,
        meta: isMac,
      ): () {
        if (directory != null && _controller.hasClipboard) {
          FileUiActions.pasteHere(context);
        }
      },
      SingleActivator(
        LogicalKeyboardKey.keyF,
        control: !isMac,
        meta: isMac,
      ): () {
        if (directory != null) {
          _controller.toggleSearch();
        }
      },
      SingleActivator(
        LogicalKeyboardKey.keyN,
        control: !isMac,
        meta: isMac,
        shift: true,
      ): () {
        if (directory != null) {
          FileUiActions.createFolder(context);
        }
      },
      const SingleActivator(LogicalKeyboardKey.f2): () {
        if (_controller.selectedCount == 1 &&
            _controller.selectedItems.isNotEmpty) {
          FileUiActions.renameItem(context, _controller.selectedItems.first);
        }
      },
      const SingleActivator(LogicalKeyboardKey.delete): () {
        if (_controller.isSelectionMode) {
          FileUiActions.deletePaths(
            context,
            _controller.selectedPaths.value.toList(),
          );
        }
      },
    };
  }
}

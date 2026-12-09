import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:filemanager/data/enums.dart';
import 'package:filemanager/helper/file_utils.dart';
import 'package:filemanager/services/directory_listing_service.dart';
import 'package:filemanager/services/file_operations_service.dart';

void main() {
  group('FileUtils', () {
    test('formatBytes formats sizes accurately', () {
      expect(FileUtils.formatBytes(0), '0 B');
      expect(FileUtils.formatBytes(512), '512 B');
      expect(FileUtils.formatBytes(1024), '1.00 KB');
      expect(FileUtils.formatBytes(1024 * 1024), '1.00 MB');
    });

    test('validateName rejects empty and invalid characters', () {
      expect(FileUtils.validateName(''), isNotNull);
      expect(FileUtils.validateName('   '), isNotNull);
      expect(FileUtils.validateName('..'), isNotNull);
      expect(FileUtils.validateName('bad/name'), isNotNull);
      expect(FileUtils.validateName('bad:name'), isNotNull);
      expect(FileUtils.validateName('valid_file.txt'), isNull);
    });

    test('isSameOrSubPath detects nested paths', () {
      expect(
        FileUtils.isSameOrSubPath(r'C:\Test\Folder', r'C:\Test\Folder'),
        isTrue,
      );
      expect(
        FileUtils.isSameOrSubPath(r'C:\Test\Folder', r'C:\Test\Folder\Sub'),
        isTrue,
      );
      expect(
        FileUtils.isSameOrSubPath(r'C:\Test\Folder', r'C:\Test\Other'),
        isFalse,
      );
    });
  });

  group('FileOperationsService & DirectoryListingService', () {
    late Directory tempRoot;

    setUp(() async {
      tempRoot = await Directory.systemTemp.createTemp('sfm_test_');
    });

    tearDown(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('creates, renames, lists, and deletes files and folders', () async {
      final folder = await FileOperationsService.createFolder(tempRoot, 'Docs');
      expect(await folder.exists(), isTrue);

      final file = await FileOperationsService.createFile(folder, 'notes.txt');
      await File(file.path).writeAsString('hello world');

      final renamed = await FileOperationsService.rename(file, 'Notes.txt');
      expect(p.basename(renamed.path), 'Notes.txt');
      expect(await File(renamed.path).readAsString(), 'hello world');

      final items = await DirectoryListingService.listDirectory(
        tempRoot,
        sortField: SortField.name,
        ascending: true,
        showHidden: false,
      );
      expect(items.length, 1);
      expect(items.first.name, 'Docs');
      expect(items.first.isDirectory, isTrue);

      final props = await FileOperationsService.calculateFolderProperties(folder);
      expect(props.fileCount, 1);
      expect(props.folderCount, 0);
      expect(props.totalBytes, 11);

      final delResult = await FileOperationsService.deleteEntities([folder.path]);
      expect(delResult.successCount, 1);
      expect(await folder.exists(), isFalse);
    });

    test('copy and move handle conflicts and prevent self-nesting', () async {
      final srcDir = await FileOperationsService.createFolder(tempRoot, 'Src');
      final dstDir = await FileOperationsService.createFolder(tempRoot, 'Dst');
      final f1 = await FileOperationsService.createFile(srcDir, 'a.txt');
      await File(f1.path).writeAsString('content1');

      // Copy into Dst
      final copyRes = await FileOperationsService.transferEntities(
        sourcePaths: [f1.path],
        destinationDir: dstDir,
        isCut: false,
        conflictResolution: ConflictResolution.keepBoth,
      );
      expect(copyRes.successCount, 1);
      expect(await File(p.join(dstDir.path, 'a.txt')).exists(), isTrue);

      // Copy again with keepBoth -> creates "a (1).txt"
      final dupRes = await FileOperationsService.transferEntities(
        sourcePaths: [f1.path],
        destinationDir: dstDir,
        isCut: false,
        conflictResolution: ConflictResolution.keepBoth,
      );
      expect(dupRes.successCount, 1);
      expect(await File(p.join(dstDir.path, 'a (1).txt')).exists(), isTrue);

      // Prevent copying folder into itself
      final nestedSub = await FileOperationsService.createFolder(srcDir, 'Sub');
      final selfRes = await FileOperationsService.transferEntities(
        sourcePaths: [srcDir.path],
        destinationDir: nestedSub,
        isCut: false,
        conflictResolution: ConflictResolution.keepBoth,
      );
      expect(selfRes.hasErrors, isTrue);

      // Move f1 into Dst with replace
      final moveRes = await FileOperationsService.transferEntities(
        sourcePaths: [f1.path],
        destinationDir: dstDir,
        isCut: true,
        conflictResolution: ConflictResolution.replace,
      );
      expect(moveRes.successCount, 1);
      expect(await File(f1.path).exists(), isFalse);
    });

    test('hidden filter and recursive search work correctly', () async {
      await FileOperationsService.createFile(tempRoot, '.hidden_file');
      final sub = await FileOperationsService.createFolder(tempRoot, 'Sub');
      await FileOperationsService.createFile(sub, 'target_report.pdf');

      final visible = await DirectoryListingService.listDirectory(
        tempRoot,
        sortField: SortField.name,
        ascending: true,
        showHidden: false,
      );
      expect(visible.map((e) => e.name), ['Sub']);

      final withHidden = await DirectoryListingService.listDirectory(
        tempRoot,
        sortField: SortField.name,
        ascending: true,
        showHidden: true,
      );
      expect(withHidden.length, 2);

      final searchResults = await DirectoryListingService.searchRecursive(
        tempRoot,
        query: 'report',
        showHidden: false,
      );
      expect(searchResults.length, 1);
      expect(searchResults.first.name, 'target_report.pdf');
    });
  });
}

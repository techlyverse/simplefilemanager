class FolderPropertiesModel {
  const FolderPropertiesModel({
    required this.totalBytes,
    required this.fileCount,
    required this.folderCount,
  });

  final int totalBytes;
  final int fileCount;
  final int folderCount;
}

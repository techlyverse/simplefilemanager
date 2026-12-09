enum LayoutType { mobile, tablet, desktop }

enum EntityType { directory, image, video, audio, document, archive, other }

enum DriveKind {
  internal,
  sdCard,
  fixed,
  removable,
  network,
  optical,
  ram,
  systemRoot,
}

enum SortField { name, size, modified, type }

enum ClipboardMode { copy, cut }

enum ConflictResolution { replace, keepBoth, skip }

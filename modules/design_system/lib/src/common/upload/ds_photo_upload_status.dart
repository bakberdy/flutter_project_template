/// Figma property `Status` of `Mobile/PhotoUpload` and
/// `Desktop/PhotoUpload`.
enum DsPhotoUploadStatus {
  /// Nothing chosen: the add prompt with the choose button.
  empty,

  /// A photo is chosen and waits for upload: Upload and Remove.
  selected,

  /// Uploading: progress and Cancel.
  uploading,

  /// Uploaded: Remove.
  uploaded,

  /// The upload failed: the status in `Error`, Upload (again) and Remove.
  error,
}

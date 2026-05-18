/// Cloudinary configuration — **fill these in before running uploads**.
///
/// Both values are public (they ship inside the app bundle) — that is
/// intentional. Security relies on the upload preset being configured as
/// **Unsigned** in the Cloudinary dashboard, which sandboxes what the
/// public client can do (folder restrictions, allowed formats, max file
/// size, …).
///
/// To get the values:
///   1. Cloudinary dashboard → top of page → "Product environment credentials"
///      → copy the **Cloud name** (e.g. `dxyz12345`).
///   2. Settings → Upload → "Add upload preset"
///      → Signing Mode: **Unsigned**
///      → Set Folder: `prescriptions` (recommended)
///      → Save → copy the preset name (e.g. `dwac_prescriptions`).
///
/// NEVER paste the API secret here. The unsigned preset replaces the need
/// for signing on the client.
class CloudinaryConfig {
  /// Your Cloudinary cloud name.
  static const String cloudName = 'dtdxgflhl';

  /// The name of the **unsigned** upload preset. Create it in the dashboard:
  /// Settings → Upload → Add upload preset → Signing Mode: Unsigned.
  static const String uploadPreset = 'dwac_prescriptions';

  /// Optional: root folder where prescriptions land on Cloudinary.
  /// The user's id is appended automatically.
  static const String prescriptionsFolder = 'prescriptions';

  static bool get isConfigured =>
      cloudName.isNotEmpty && uploadPreset.isNotEmpty;
}

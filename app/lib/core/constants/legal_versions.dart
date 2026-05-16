/// D8.032 - Legal version constants.
///
/// Single source of truth for the Privacy Policy + Terms of Service
/// version strings the user has consented to. Bump these whenever the
/// `web/src/app/{privacy,terms}/page.tsx` content changes; the next
/// sign-in then surfaces a re-acceptance modal until the user re-agrees
/// and we UPSERT the eula_acceptances row.
///
/// Format: ISO 8601 date string (YYYY-MM-DD) matching the "Last updated"
/// header on the web pages. Strings are immutable once shipped to a
/// release - never edit a version, always add a new one.
class LegalVersions {
  LegalVersions._();

  /// Current Privacy Policy version. Mirror the date in
  /// web/src/app/privacy/page.tsx ("Derniere mise a jour").
  static const String privacy = '2026-05-16';

  /// Current Terms of Service version. Mirror the date in
  /// web/src/app/terms/page.tsx ("Derniere mise a jour").
  static const String terms = '2026-05-16';

  /// Public URL of the Privacy Policy, used by url_launcher.
  static const String privacyUrl = 'https://rivala.app/privacy';

  /// Public URL of the Terms of Service, used by url_launcher.
  static const String termsUrl = 'https://rivala.app/terms';
}

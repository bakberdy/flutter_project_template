# client_preferences

Client preferences feature module. It owns locale and theme preferences, their persistence and synchronization, navigation, localization, DI, constants, and module assets. It also owns the legal documents (`legal_documents`, BRQ-14 S2): the list and the document pages, open to guests, with the last downloaded version kept for offline reading.

The public localization configuration is the single locale source of truth for the client app. Internal context extensions expose module localization and assets as `context.l10n` and `context.assets` only inside the package.


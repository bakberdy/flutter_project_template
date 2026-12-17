import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_document.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_state.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/settings_data.dart';

const personalDataDocument = ConsentDocument(
  type: 'personal_data_consent',
  version: '1.0',
);
const marketingDocument = ConsentDocument(
  type: 'consent_c5_marketing',
  version: '1.2',
);
const locationDocument = ConsentDocument(
  type: 'consent_c2_location',
  version: '1.0',
);

const settingsData = SettingsData(
  feedPersonalized: true,
  personalData: ConsentState(granted: true, documents: [personalDataDocument]),
  location: ConsentState(granted: false, documents: [locationDocument]),
  marketing: ConsentState(granted: true, documents: [marketingDocument]),
  marketingMaxPerWeek: 2,
);

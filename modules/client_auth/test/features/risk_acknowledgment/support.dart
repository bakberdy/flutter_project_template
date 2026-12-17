import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/acknowledgment_document.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/risk_acknowledgment_state.dart';

const termsV1 = AcknowledgmentDocument(
  type: 'terms_of_service',
  version: '1.0',
);
const rulesV1 = AcknowledgmentDocument(type: 'community_rules', version: '1.0');

const staleState = RiskAcknowledgmentState(
  isCurrent: false,
  documents: [termsV1, rulesV1],
);
const currentState = RiskAcknowledgmentState(
  isCurrent: true,
  documents: [termsV1, rulesV1],
);

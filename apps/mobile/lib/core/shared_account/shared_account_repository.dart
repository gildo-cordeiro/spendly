import 'package:spendly_api/spendly_api.dart';

import '../api/api_failure.dart';
import '../auth/auth_repository.dart';
import '../date/reference_month.dart';

class SharedAccountRepository {
  SharedAccountRepository(this._auth);

  static const _defaultName = 'Casa';

  final AuthRepository _auth;

  Future<SharedAccount?> account() async {
    try {
      return await _auth.authorized(
        (api, headers) =>
            api.getSharedAccountApi().getSharedAccount(headers: headers),
      );
    } on RequestFailure catch (failure) {
      if (failure.code == ErrorCode.NOT_FOUND) {
        return null;
      }
      rethrow;
    }
  }

  Future<List<SharedAccountInvitation>> invitations() async {
    final invitations = await _auth.authorized(
      (api, headers) => api.getSharedAccountApi().listSharedAccountInvitations(
        headers: headers,
      ),
    );
    return invitations.toList();
  }

  /// Cria a conta se a pessoa ainda não tem uma e convida o e-mail.
  Future<SharedAccountInvitation> invite(String email) async {
    if (await account() == null) {
      await _auth.authorized(
        (api, headers) => api.getSharedAccountApi().createSharedAccount(
          sharedAccountRequest: SharedAccountRequest(
            (b) => b.name = _defaultName,
          ),
          headers: headers,
        ),
      );
    }
    return _auth.authorized(
      (api, headers) => api.getSharedAccountApi().inviteToSharedAccount(
        invitationRequest: InvitationRequest((b) => b.email = email),
        headers: headers,
      ),
    );
  }

  Future<void> cancelInvitation(String id) => _auth.authorized(
    (api, headers) => api.getSharedAccountApi().cancelSharedAccountInvitation(
      id: id,
      headers: headers,
    ),
  );

  Future<InvitationPreview> inspectInvitation(String token) => _auth.authorized(
    (api, headers) => api.getSharedAccountApi().inspectSharedAccountInvitation(
      invitationTokenRequest: InvitationTokenRequest((b) => b.token = token),
      headers: headers,
    ),
  );

  Future<SharedAccount> acceptInvitation(String token) => _auth.authorized(
    (api, headers) => api.getSharedAccountApi().acceptSharedAccountInvitation(
      invitationTokenRequest: InvitationTokenRequest((b) => b.token = token),
      headers: headers,
    ),
  );

  Future<void> declineInvitation(String token) => _auth.authorized(
    (api, headers) => api.getSharedAccountApi().declineSharedAccountInvitation(
      invitationTokenRequest: InvitationTokenRequest((b) => b.token = token),
      headers: headers,
    ),
  );

  Future<void> leave() => _auth.authorized(
    (api, headers) =>
        api.getSharedAccountApi().leaveSharedAccount(headers: headers),
  );

  Future<Settlement> settlement(ReferenceMonth month) => _auth.authorized(
    (api, headers) => api.getSettlementApi().getSettlement(
      month: month.toApi(),
      headers: headers,
    ),
  );

  Future<void> updateSettlementSettings(SettlementSettingsRequest request) =>
      _auth.authorized(
        (api, headers) => api.getSettlementApi().updateSettlementSettings(
          settlementSettingsRequest: request,
          headers: headers,
        ),
      );

  Future<void> addSettlementPayment(SettlementPaymentRequest request) =>
      _auth.authorized(
        (api, headers) => api.getSettlementApi().createSettlementPayment(
          settlementPaymentRequest: request,
          headers: headers,
        ),
      );

  Future<void> removeSettlementPayment(String id) => _auth.authorized(
    (api, headers) => api.getSettlementApi().deleteSettlementPayment(
      id: id,
      headers: headers,
    ),
  );
}

// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_safety/src/features/blocks/data/api/blocks_api.dart';
import 'package:client_safety/src/features/blocks/data/datasources/blocks_remote_data_source.dart';
import 'package:client_test_support/src/client_safety/safety/fake_safety_server.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The blocks of the viewer (BRQ-11 S3, R6): a guest gets 401 (guests
/// cannot block, 4.2); blocking oneself is `CANNOT_BLOCK_SELF`; a moderator
/// is `BLOCK_TARGET_NOT_ALLOWED`; an unknown person `BLOCK_TARGET_NOT_FOUND`;
/// blocking an already blocked person returns the existing block; an
/// unblock of a person who is not blocked is `BLOCK_NOT_FOUND`.
class FakeBlocksRemoteDataSource implements BlocksRemoteDataSource {
  FakeBlocksRemoteDataSource(this._server, this._session);

  final FakeSafetyServer _server;
  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'blocks.list';
  static const createOp = 'blocks.create';
  static const deleteOp = 'blocks.delete';

  void _requireSignedIn(String method) {
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: '/v1/blocks',
        method: method,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
  }

  @override
  Future<BlockEntryPageResponse> list() async {
    await FakeCallControl.instance.enter(listOp);
    _requireSignedIn('GET');
    return BlockEntryPageResponse(
      items: List.of(_server.blockEntries),
      pagination: _page(_server.blockEntries.length),
    );
  }

  @override
  Future<BlockResponse> create(String userId) async {
    await FakeCallControl.instance.enter(createOp);
    _requireSignedIn('POST');
    if (userId == _session.viewer.userId) {
      throw fakeClientApiError(
        path: '/v1/blocks',
        method: 'POST',
        statusCode: 400,
        errorCode: 'CANNOT_BLOCK_SELF',
      );
    }
    final person = _server.people[userId];
    if (person == null) {
      throw fakeClientApiError(
        path: '/v1/blocks',
        method: 'POST',
        statusCode: 404,
        errorCode: 'BLOCK_TARGET_NOT_FOUND',
      );
    }
    if (person.kind == FakeSafetyPersonKind.moderator) {
      throw fakeClientApiError(
        path: '/v1/blocks',
        method: 'POST',
        statusCode: 403,
        errorCode: 'BLOCK_TARGET_NOT_ALLOWED',
      );
    }
    for (final entry in _server.blockEntries) {
      if (entry.blockedUser.userId == userId) {
        return BlockResponse(
          blockedUser: entry.blockedUser,
          createdAt: entry.createdAt,
        );
      }
    }
    final entry = BlockEntry(
      blockedUser: _server.personRef(userId, person.name),
      createdAt: _server.now,
    );
    _server.blockEntries.add(entry);
    return BlockResponse(
      blockedUser: entry.blockedUser,
      createdAt: entry.createdAt,
    );
  }

  @override
  Future<void> delete(String userId) async {
    await FakeCallControl.instance.enter(deleteOp);
    _requireSignedIn('DELETE');
    final before = _server.blockEntries.length;
    _server.blockEntries.removeWhere((e) => e.blockedUser.userId == userId);
    if (_server.blockEntries.length == before) {
      throw fakeClientApiError(
        path: '/v1/blocks/$userId',
        method: 'DELETE',
        statusCode: 404,
        errorCode: 'BLOCK_NOT_FOUND',
      );
    }
  }

  static PaginationMeta _page(int count) => PaginationMeta(
    page: 1,
    limit: 100,
    totalItems: count,
    totalPages: 1,
    hasNext: false,
    hasPrevious: false,
  );
}

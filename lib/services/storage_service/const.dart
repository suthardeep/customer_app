class StorageConst {
  StorageConst._();

  static _Keys? _keys;

  //ignore: library_private_types_in_public_api
  static _Keys get keys => _keys ??= _Keys._();

  static _BoxKey? _boxKey;

  //ignore: library_private_types_in_public_api
  static _BoxKey get boxKey => _boxKey ??= _BoxKey._();
}

class _Keys {
  _Keys._();

  final String user = "user";
  final String encryptedKey = "encryptedKey";
}

class _BoxKey {
  _BoxKey._();

  final user = "user";
  final apiRes = "api_res";
  final isAccepted = "is_accepted";
  final isRejected = "is_rejected";
  final isAcceptedData = "is_accepted_data";
  final globalBox = "global_box";
}


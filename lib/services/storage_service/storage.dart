import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:aavak_egs/api/api_const.dart';
import 'package:aavak_egs/models/user_model.dart';
import 'package:aavak_egs/services/storage_service/const.dart';
import 'package:aavak_egs/utils/path_utils.dart';

import '../../utils/logs_utils.dart';

class Storage {
  static Storage? _instance;

  late FlutterSecureStorage _storage;
  late BoxCollection _boxCollection;

  late CollectionBox _userBox;
  late CollectionBox _apiResBox;
  late CollectionBox globalBox;

  /// one time initial
  static Storage get instance {
    _instance ??= Storage._();
    return _instance!;
  }

  Storage._() {
    _storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );
  }

  @pragma('vm:entry-point')
  Future<void> initHive() async {
    _boxCollection = await BoxCollection.open(
      "app_database",
      {
        StorageConst.boxKey.user,
        StorageConst.boxKey.apiRes,
        StorageConst.boxKey.globalBox,
      },
      path: await PathUtils.instance.getTempDir(),
    );

    _userBox = await _boxCollection.openBox(StorageConst.boxKey.user);
    _apiResBox = await _boxCollection.openBox(StorageConst.boxKey.apiRes);
    globalBox = await _boxCollection.openBox(StorageConst.boxKey.globalBox);
  }

  /// USER METHODS ///////////////////////////////////////////////////////////
  Future<void> saveUser(UserModel user) async {
    try {
      await _userBox.put(StorageConst.keys.user, user.toString());
    } catch (e) {
      LogsUtils.error(
          "Error on write user in local storage\n Error : ${e.toString()}",
          name: "Storage");
    }
  }

  Future<UserModel?> getUser() async {
    try {
      final str = await _userBox.get(StorageConst.keys.user);
      if (str != null) {
        return UserModel.fromString(str);
      }
      return null;
    } catch (e) {
      LogsUtils.error("There is no user save in local storage", name: "Storage");
      return null;
    }
  }

  Future<void> removeUser() async {
    try {
      await _userBox.delete(StorageConst.keys.user);
    } catch (e) {
      LogsUtils.error(
          "Error on removing user details in secure storage\n Error : ${e.toString()}",
          name: "Storage");
    }
  }

  Future<void> removeCacheApiResponse() async {
    try {
      await _apiResBox.delete(StorageConst.boxKey.apiRes);
    } catch (e) {
      LogsUtils.error(
          "Error on removing api cache in storage\n Error : ${e.toString()}",
          name: "Storage");
    }
  }

  /// ***************************** STORAGE METHOD *****************************
  Future<void> write({
    required String key,
    required String value,
  }) =>
      _storage.write(key: key, value: value);

  Future<String?> read({required String key}) => _storage.read(key: key);

  Future<void> delete({required String key}) => _storage.delete(key: key);

  Future<void> deleteAll() async {
    await removeUser();
    await removeCacheApiResponse();
  }

  /// ApiRes METHODS ///////////////////////////////////////////////////////////

  Future<void> saveApiRes({
    required String endpoint,
    required String value,
    required Map<String, dynamic> param,
  }) async {
    try {
      final key = ApiConst.baseUrl + endpoint + param.toString();
      await _apiResBox.put(key, value);
    } catch (e) {
      LogsUtils.error(
          "Error on save api response of $endpoint in storage\n Error : ${e.toString()}",
          name: "Storage");
    }
  }

  Future<void> saveApiResFromJson({
    required String endpoint,
    required dynamic data,
    required Map<String, dynamic> param,
  }) async {
    try {
      final key = ApiConst.baseUrl + endpoint + param.toString();
      final value = {
        "success": true,
        "data": data,
      };
      await _apiResBox.put(key, jsonEncode(value));
    } catch (e) {
      LogsUtils.error(
          "Error on save api response of $endpoint in storage\n Error : ${e.toString()}",
          name: "Storage");
    }
  }

  Future<String?> getApiRes({
    required String endpoint,
    required Map<String, dynamic> param,
  }) async {
    try {
      final key = ApiConst.baseUrl + endpoint + param.toString();
      return await _apiResBox.get(key);
    } catch (e) {
      LogsUtils.error(
          "Error on get api response of $endpoint in storage\n Error : ${e.toString()}",
          name: "Storage");
      return null;
    }
  }
}


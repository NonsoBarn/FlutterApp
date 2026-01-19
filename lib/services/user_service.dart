import 'package:my_app/models/user.dart';
import 'package:my_app/services/api_client.dart';

class UserService {
  final ApiClient _client;

  UserService(this._client);

  Future<User> getProfile() async {
    final response = await _client.get('/users/me');
    return User.fromJson(response['user']);
  }

  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
  }) async {
    final body = <String, dynamic>{};
    if (firstName != null) body['firstName'] = firstName;
    if (lastName != null) body['lastName'] = lastName;
    if (email != null) body['email'] = email;

    final response = await _client.patch('/users/me', body);
    return User.fromJson(response['user']);
  }

  Future<void> deleteAccount() async {
    await _client.delete('/users/me');
  }
}

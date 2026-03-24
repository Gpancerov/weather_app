import '../models/user_model.dart';

class UserService {
  UserModel currentUser = UserModel(name: 'Пользователь');

  void updateName(String newName) {
    currentUser.name = newName;
  }

  void updateProfileImage(String path) {
    currentUser.profileImagePath = path;
  }
}
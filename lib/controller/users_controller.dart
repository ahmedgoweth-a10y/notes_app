import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/user_model.dart';

class UsersController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  var users = <UserModel>[].obs;

  Future<void> addUser(String email, String username) async {
    final userId = DateTime.now().millisecondsSinceEpoch.toString();
    final newUser = UserModel(id: userId, email: email, username: username);
    await _db.collection('Users').doc(userId).set(newUser.toMap());
    users.add(newUser);
  }
}

import 'package:intl/intl.dart';
import '../../domain/entity/user_entity.dart';

class UserModel {
  static UserEntity fromJson(Map<String, dynamic> json, int index) {
    final login = json['login'] as Map<String, dynamic>;
    final uuid = login['uuid'] as String;

    final name = json['name'] as Map<String, dynamic>;
    final first = name['first'] as String;
    final last = name['last'] as String;

    final dob = json['dob'] as Map<String, dynamic>;
    final age = dob['age'] as int;
    final dobDateStr = dob['date'] as String;
    
    // Parse date of birth string nicely
    String dobFormatted = '';
    try {
      final parsedDate = DateTime.parse(dobDateStr);
      dobFormatted = DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (_) {
      dobFormatted = dobDateStr.split('T')[0];
    }

    final picture = json['picture'] as Map<String, dynamic>;
    final large = picture['large'] as String;
    final medium = picture['medium'] as String;
    final thumbnail = picture['thumbnail'] as String;

    final location = json['location'] as Map<String, dynamic>;
    final city = location['city'] as String;
    final state = location['state'] as String;

    final registered = json['registered'] as Map<String, dynamic>;
    final registeredAge = registered['age'] as int;
    final gender = json['gender'] as String? ?? 'female';

    return UserEntity.fromSeeded(
      id: uuid,
      index: index,
      firstName: first,
      lastName: last,
      age: age,
      photoLarge: large,
      photoMedium: medium,
      photoThumb: thumbnail,
      city: city,
      state: state,
      registeredAge: registeredAge,
      dobStr: dobFormatted,
      gender: gender,
    );
  }
}

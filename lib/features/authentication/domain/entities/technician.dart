import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'technician.freezed.dart';

@freezed
abstract class Technician with _$Technician {
  const factory Technician({
    required String id,
    required String fullName,
    required String email,
    required TechnicianStatus status,
    String? avatarUrl,
    String? phone,
    @Default(<String>[]) List<String> skills,
  }) = _Technician;
}

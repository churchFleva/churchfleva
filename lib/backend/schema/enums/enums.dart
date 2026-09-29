import 'package:collection/collection.dart';

enum OtpVerification {
  pending,
  failed,
  verified,
}

enum PaymentMethod {
  Mpesa,
  MixByYas,
  AirtelMoney,
}

extension FFEnumExtensions<T extends Enum> on T {
  String serialize() => name;
}

extension FFEnumListExtensions<T extends Enum> on Iterable<T> {
  T? deserialize(String? value) =>
      firstWhereOrNull((e) => e.serialize() == value);
}

T? deserializeEnum<T>(String? value) {
  switch (T) {
    case (OtpVerification):
      return OtpVerification.values.deserialize(value) as T?;
    case (PaymentMethod):
      return PaymentMethod.values.deserialize(value) as T?;
    default:
      return null;
  }
}

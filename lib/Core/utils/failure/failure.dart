abstract class Failure {
  final String errorMessage;
  const Failure(this.errorMessage);

  String get message => errorMessage;

  @override
  String toString() => errorMessage;
}
import 'package:notebytime_app/app/app.dart';
import 'package:notebytime_app/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}

import 'package:material_ui/material_ui.dart';
import 'package:vakit_rehberi/screens/home_screen.dart';
import 'package:vakit_rehberi/services/app_state.dart';
import 'package:vakit_rehberi/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  state.initialize();
  runApp(VakitRehberiApp(state: state));
}

class VakitRehberiApp extends StatelessWidget {
  const VakitRehberiApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Vakit Rehberi',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: HomeScreen(state: state),
        );
      },
    );
  }
}

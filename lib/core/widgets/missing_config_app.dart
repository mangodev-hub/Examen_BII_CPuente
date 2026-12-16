import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Se muestra si la app se compiló sin las credenciales de Supabase,
/// en lugar de fallar al primer acceso a la base de datos.
class MissingConfigApp extends StatelessWidget {
  const MissingConfigApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Builder(
        builder: (BuildContext context) {
          final TextTheme text = Theme.of(context).textTheme;
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.warningSoft,
                      child: Icon(
                        Icons.cloud_off_rounded,
                        size: 40,
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Falta configurar Supabase',
                      style: text.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Copia env.example.json como env.json, completa la URL '
                      'y la clave pública, y ejecuta:\n\n'
                      'flutter run --dart-define-from-file=env.json',
                      style: text.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

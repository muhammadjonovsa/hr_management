import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_settings.dart';
import 'core/app_config.dart';
import 'core/token_storage.dart';
import 'core/api_client.dart';
import 'data/api/auth_api.dart';
import 'data/api/employee_api.dart';
import 'data/api/department_api.dart';
import 'data/api/staff_position_api.dart';
import 'data/api/vacation_api.dart';
import 'data/api/sick_leave_api.dart';
import 'data/api/punishment_api.dart';
import 'data/api/award_api.dart';
import 'data/api/pensioner_api.dart';
import 'data/api/document_api.dart';
import 'data/api/user_api.dart';
import 'data/providers/app_data_provider.dart';
import 'ui/core/design_system.dart';
import 'ui/main_presentation_screen.dart';
import 'ui/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  await tokenStorage.init();

  await AppSettings.instance.init();

  await AppConfig.init();

  final apiClient = ApiClient(tokenStorage);

  final authApi = AuthApi(apiClient);
  final employeeApi = EmployeeApi(apiClient);
  final departmentApi = DepartmentApi(apiClient);
  final staffPositionApi = StaffPositionApi(apiClient);
  final vacationApi = VacationApi(apiClient);
  final sickLeaveApi = SickLeaveApi(apiClient);
  final punishmentApi = PunishmentApi(apiClient);
  final awardApi = AwardApi(apiClient);
  final pensionerApi = PensionerApi(apiClient);
  final documentApi = DocumentApi(apiClient);
  final userApi = UserApi(apiClient);

  final dataProvider = AppDataProvider(
    authApi: authApi,
    employeeApi: employeeApi,
    departmentApi: departmentApi,
    staffPositionApi: staffPositionApi,
    vacationApi: vacationApi,
    sickLeaveApi: sickLeaveApi,
    punishmentApi: punishmentApi,
    awardApi: awardApi,
    pensionerApi: pensionerApi,
    documentApi: documentApi,
    userApi: userApi,
    tokenStorage: tokenStorage,
  );

  runApp(HrManagementApp(dataProvider: dataProvider));
}

class _DesktopScrollBehavior extends MaterialScrollBehavior {
  const _DesktopScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class HrManagementApp extends StatefulWidget {
  final AppDataProvider dataProvider;

  const HrManagementApp({super.key, required this.dataProvider});

  @override
  State<HrManagementApp> createState() => _HrManagementAppState();
}

class _HrManagementAppState extends State<HrManagementApp> {
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final hasTokens = await widget.dataProvider.tryAutoLogin();
    if (mounted) {
      setState(() {
        _initializing = false;
      });
      if (hasTokens) {
        widget.dataProvider.loadAll();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AppSettings.instance),
        ChangeNotifierProvider.value(value: widget.dataProvider),
      ],
      child: Consumer<AppSettings>(
        builder: (context, settings, _) {
          return _buildApp();
        },
      ),
    );
  }

  Widget _buildApp() {
    final isDark = AppDesign.dark;
    final bg = AppDesign.backgroundLight;
    final card = AppDesign.cardWhite;
    final primary = AppDesign.primaryBlue;
    final onSurface = AppDesign.textDark;
    final themeData = ThemeData(
      useMaterial3: false,
      scaffoldBackgroundColor: bg,
      cardColor: card,
      dividerColor: AppDesign.borderColor,
      hintColor: AppDesign.textMuted,
      dialogTheme: DialogThemeData(backgroundColor: card),
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primary,
        onPrimary: isDark ? const Color(0xFF0B1B2E) : Colors.white,
        secondary: primary,
        onSecondary: isDark ? const Color(0xFF0B1B2E) : Colors.white,
        error: AppDesign.dangerRed,
        onError: Colors.white,
        surface: card,
        onSurface: onSurface,
        surfaceContainerHighest: AppDesign.tableHeaderBg,
        onSurfaceVariant: AppDesign.textMuted,
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: onSurface),
        bodyMedium: TextStyle(color: onSurface),
        bodySmall: TextStyle(color: onSurface),
        titleLarge: TextStyle(color: primary),
        titleMedium: TextStyle(color: primary),
        labelLarge: TextStyle(color: primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF14171B) : const Color(0xFFF5F7FA),
        labelStyle: TextStyle(color: AppDesign.textMuted),
        hintStyle: AppDesign.hintStyle,
        enabledBorder: OutlineInputBorder(
          borderRadius: AppDesign.borderRadiusInput,
          borderSide: BorderSide(color: AppDesign.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppDesign.borderRadiusInput,
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        border: OutlineInputBorder(
          borderRadius: AppDesign.borderRadiusInput,
          borderSide: BorderSide(color: AppDesign.borderColor),
        ),
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HR Management',
      scrollBehavior: const _DesktopScrollBehavior(),
      theme: themeData,
      darkTheme: themeData,
      themeMode: AppSettings.instance.themeMode,
      home: Consumer<AppDataProvider>(
        builder: (context, data, _) {
          if (_initializing) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (!data.authenticated) {
            return LoginScreen(
              onLoginSuccess: () {
                data.loadAll();
              },
            );
          }
          return const MainPresentationScreen();
        },
      ),
    );
  }
}


